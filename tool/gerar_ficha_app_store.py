"""Monta a ficha da App Store no formato do `fastlane deliver`.

Uso (na raiz do projeto):

    python tool/gerar_ficha_app_store.py               # gera em build/ficha-app-store/
    python tool/gerar_ficha_app_store.py --verificar   # só valida, não escreve nada
    python tool/gerar_ficha_app_store.py --saida <pasta>

Fonte única dos textos: docs/loja/app-store.md (nome, subtítulo, texto
promocional, palavras-chave e descrição de cada idioma, mais a tabela
"Dados gerais") e, para as notas da revisão, o bloco de código da seção
"Informações para a revisão" de docs/loja/formularios.md. Capturas:
docs/loja/capturas/app-store/<idioma>/NN-*.png (1290 x 2796). As "Novidades
desta versão" são as mesmas da Play: distribution/whatsnew/whatsnew-<idioma>.

Saída (nomes conferidos na documentação do deliver,
https://docs.fastlane.tools/actions/deliver/, e no código dele,
deliver/lib/deliver/upload_metadata.rb):

    metadata/<locale>/{name,subtitle,promotional_text,keywords,description,
                       privacy_url,support_url,marketing_url,release_notes}.txt
    metadata/{copyright,primary_category,primary_first_sub_category,
              primary_second_sub_category}.txt
    metadata/review_information/notes.txt
    screenshots/<locale>/NN-*.png

Não gera contato da revisão (nome, telefone, e-mail) nem conta demo: isso
fica à mão no App Store Connect.

Só usa a biblioteca padrão do Python (roda no CI sem instalar nada).
"""

import argparse
import re
import shutil
import struct
import sys
from pathlib import Path

RAIZ = Path(__file__).resolve().parent.parent
FICHA = RAIZ / 'docs' / 'loja' / 'app-store.md'
FORMULARIOS = RAIZ / 'docs' / 'loja' / 'formularios.md'
CAPTURAS = RAIZ / 'docs' / 'loja' / 'capturas' / 'app-store'
NOVIDADES = RAIZ / 'distribution' / 'whatsnew'
SAIDA_PADRAO = RAIZ / 'build' / 'ficha-app-store'

# Locale da Apple (como o deliver chama a pasta) → (seção de app-store.md,
# pasta das capturas). Os dois espanhóis usam o mesmo texto e as mesmas
# capturas (es-419); o italiano da Apple é só "it".
LOCALES = {
    'pt-BR': ('Português (Brasil)', 'pt-BR'),
    'en-US': ('Inglês (EUA)', 'en-US'),
    'es-MX': ('Espanhol (México) e Espanhol (Espanha)', 'es-419'),
    'es-ES': ('Espanhol (México) e Espanhol (Espanha)', 'es-419'),
    'fr-FR': ('Francês (França)', 'fr-FR'),
    'de-DE': ('Alemão', 'de-DE'),
    'it': ('Italiano', 'it-IT'),
}

# Campo em negrito de cada idioma → (arquivo do deliver, limite em caracteres).
CAMPOS = {
    'Nome': ('name', 30),
    'Subtítulo': ('subtitle', 30),
    'Texto promocional': ('promotional_text', 170),
    'Palavras-chave': ('keywords', 100),
    'Descrição': ('description', 4000),
}

# Linha da tabela "Dados gerais" → arquivo do deliver.
URLS = {
    'URL da política de privacidade': 'privacy_url',
    'URL de suporte': 'support_url',
    'URL de marketing (opcional)': 'marketing_url',
}

# Códigos de categoria do deliver (lista "GAMES_*" da documentação).
CATEGORIAS = {
    'primary_category': 'GAMES',
    'primary_first_sub_category': 'GAMES_PUZZLE',
    'primary_second_sub_category': 'GAMES_CASUAL',
}

CAPTURAS_POR_IDIOMA = 6
TAMANHO_CAPTURA = (1290, 2796)
LIMITE_NOTAS = 4000
LIMITE_NOVIDADES = 500  # o da Play, que usa o mesmo texto


class Erros:
    def __init__(self):
        self.lista = []
        self.avisos = []

    def erro(self, msg):
        self.lista.append(msg)

    def aviso(self, msg):
        self.avisos.append(msg)


def secoes(texto, nivel):
    """{título: conteúdo} das seções com [nivel] cerquilhas."""
    marca = '#' * nivel + ' '
    partes = {}
    atual = None
    for linha in texto.splitlines(keepends=True):
        if linha.startswith(marca):
            atual = linha[len(marca):].strip()
            partes[atual] = ''
        elif linha.startswith('#') and len(linha) - len(linha.lstrip('#')) <= nivel:
            atual = None
        elif atual is not None:
            partes[atual] += linha
    return partes


def bloco_depois(texto, rotulo):
    """O primeiro bloco ```text que vem depois de **[rotulo]**."""
    m = re.search(r'^\*\*' + re.escape(rotulo) + r'\*\*.*?\n```text\n(.*?)\n```', texto, re.S | re.M)
    return m.group(1).strip() if m else None


def dados_gerais(texto, e):
    tabela = secoes(texto, 2).get('Dados gerais', '')
    linhas = {}
    for linha in tabela.splitlines():
        m = re.match(r'^\|\s*(.+?)\s*\|\s*(.+?)\s*\|$', linha)
        if m:
            linhas[m.group(1)] = m.group(2)

    def valor(campo):
        if campo not in linhas:
            e.erro(f'app-store.md, "Dados gerais": falta a linha "{campo}"')
            return None
        m = re.search(r'`([^`]+)`', linhas[campo])
        if not m:
            e.erro(f'app-store.md, "Dados gerais", "{campo}": o valor deve estar entre crases')
            return None
        return m.group(1)

    gerais = {arquivo: valor(campo) for campo, arquivo in URLS.items()}
    for arquivo in URLS.values():
        url = gerais[arquivo]
        if url is not None and not url.startswith('https://'):
            e.erro(f'app-store.md, "Dados gerais": {arquivo} não é https: {url}')
    gerais['copyright'] = valor('Direitos autorais')
    categoria = linhas.get('Categoria principal', '')
    if 'Jogos' not in categoria or 'Puzzle' not in categoria or 'Casual' not in categoria:
        e.erro(
            'app-store.md, "Dados gerais", "Categoria principal" mudou: confira '
            'CATEGORIAS em tool/gerar_ficha_app_store.py'
        )
    return gerais


def textos_do_idioma(secao, nome, e):
    campos = {}
    for rotulo, (arquivo, limite) in CAMPOS.items():
        texto = bloco_depois(secao, rotulo)
        if not texto:
            e.erro(f'app-store.md, seção "{nome}": falta o bloco de "{rotulo}"')
            continue
        n = len(texto)
        if n > limite:
            e.erro(f'{nome}, {arquivo}: {n} caracteres (limite {limite})')
        if arquivo == 'keywords':
            if ' ' in texto or '\n' in texto:
                e.erro(f'{nome}, keywords: separe por vírgula, sem espaço')
            b = len(texto.encode('utf-8'))
            if b > limite:
                e.aviso(f'{nome}, keywords: {b} bytes (acima de {limite} bytes)')
        if arquivo in ('name', 'subtitle', 'promotional_text') and '\n' in texto:
            e.erro(f'{nome}, {arquivo}: deve ter uma linha só')
        campos[arquivo] = texto
    return campos


def tamanho_png(arquivo):
    with open(arquivo, 'rb') as f:
        cabeca = f.read(24)
    if cabeca[:8] != b'\x89PNG\r\n\x1a\n' or cabeca[12:16] != b'IHDR':
        return None
    return struct.unpack('>II', cabeca[16:24])


def capturas_do_idioma(pasta, e):
    dir_ = CAPTURAS / pasta
    arquivos = sorted(dir_.glob('*.png')) if dir_.is_dir() else []
    if len(arquivos) != CAPTURAS_POR_IDIOMA:
        e.erro(
            f'capturas/app-store/{pasta}: {len(arquivos)} capturas '
            f'(esperadas {CAPTURAS_POR_IDIOMA})'
        )
    for a in arquivos:
        if not re.match(r'^\d\d-[a-z0-9-]+\.png$', a.name):
            e.erro(f'capturas/app-store/{pasta}/{a.name}: nome fora do padrão NN-nome.png')
        tam = tamanho_png(a)
        if tam != TAMANHO_CAPTURA:
            achado = f'{tam[0]}x{tam[1]}' if tam else 'não é PNG'
            esperado = '{}x{}'.format(*TAMANHO_CAPTURA)
            e.erro(f'capturas/app-store/{pasta}/{a.name}: {achado} (esperado {esperado})')
    return arquivos


def notas_da_revisao(e):
    texto = FORMULARIOS.read_text(encoding='utf-8')
    secao = secoes(texto, 3).get('Informações para a revisão')
    if secao is None:
        e.erro('formularios.md: falta a seção "### Informações para a revisão"')
        return None
    m = re.search(r'```text\n(.*?)\n```', secao, re.S)
    if not m:
        e.erro('formularios.md, "Informações para a revisão": falta o bloco ```text das notas')
        return None
    notas = m.group(1).strip()
    if len(notas) > LIMITE_NOTAS:
        e.erro(f'notas da revisão: {len(notas)} caracteres (limite {LIMITE_NOTAS})')
    return notas


def novidades_do_idioma(pasta, e):
    arquivo = NOVIDADES / f'whatsnew-{pasta}'
    texto = arquivo.read_text(encoding='utf-8').strip() if arquivo.is_file() else ''
    if not texto:
        e.erro(f'distribution/whatsnew/whatsnew-{pasta}: falta o texto das novidades')
        return None
    if len(texto) > LIMITE_NOVIDADES:
        e.erro(f'whatsnew-{pasta}: {len(texto)} caracteres (limite {LIMITE_NOVIDADES})')
    if re.search(r'google|play store|android', texto, re.I):
        e.erro(f'whatsnew-{pasta}: cita o Android ou a Play Store, e a Apple recusa')
    return texto


def montar(e):
    """Lê tudo e valida. Devolve (arquivos de texto {caminho: conteúdo},
    capturas {caminho de destino: origem}, resumo por locale)."""
    texto = FICHA.read_text(encoding='utf-8')
    por_secao = secoes(texto, 2)
    gerais = dados_gerais(texto, e)
    textos = {}
    imagens = {}
    resumo = {}
    for locale, (nome, pasta) in LOCALES.items():
        secao = por_secao.get(nome)
        if secao is None:
            e.erro(f'app-store.md: falta a seção "## {nome}" ({locale})')
            continue
        campos = textos_do_idioma(secao, nome, e)
        for arquivo in URLS.values():
            campos[arquivo] = gerais[arquivo]
        campos['release_notes'] = novidades_do_idioma(pasta, e)
        for arquivo, conteudo in campos.items():
            if conteudo is not None:
                textos[f'metadata/{locale}/{arquivo}.txt'] = conteudo
        capturas = capturas_do_idioma(pasta, e)
        for a in capturas:
            imagens[f'screenshots/{locale}/{a.name}'] = a
        resumo[locale] = (campos, len(capturas))
    if gerais['copyright']:
        textos['metadata/copyright.txt'] = gerais['copyright']
    for arquivo, codigo in CATEGORIAS.items():
        textos[f'metadata/{arquivo}.txt'] = codigo
    notas = notas_da_revisao(e)
    if notas:
        textos['metadata/review_information/notes.txt'] = notas
    return textos, imagens, resumo


def escrever(saida, textos, imagens):
    # Só apaga o que este script gera, para não sobrar arquivo velho.
    for sub in ('metadata', 'screenshots'):
        shutil.rmtree(saida / sub, ignore_errors=True)
    for caminho, conteudo in textos.items():
        destino = saida / caminho
        destino.parent.mkdir(parents=True, exist_ok=True)
        destino.write_text(conteudo + '\n', encoding='utf-8', newline='\n')
    for caminho, origem in imagens.items():
        destino = saida / caminho
        destino.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(origem, destino)


def main():
    if hasattr(sys.stdout, 'reconfigure'):
        sys.stdout.reconfigure(encoding='utf-8')
        sys.stderr.reconfigure(encoding='utf-8')
    ap = argparse.ArgumentParser(description=__doc__.split('\n')[0])
    ap.add_argument('--verificar', action='store_true', help='só valida, não escreve nada')
    ap.add_argument('--saida', type=Path, default=SAIDA_PADRAO,
                    help='pasta de saída (padrão: build/ficha-app-store)')
    args = ap.parse_args()

    e = Erros()
    textos, imagens, resumo = montar(e)
    for aviso in e.avisos:
        print(f'aviso: {aviso}')
    if e.lista:
        print('A ficha da App Store tem problemas:', file=sys.stderr)
        for msg in e.lista:
            print(f'  - {msg}', file=sys.stderr)
        sys.exit(1)

    for locale, (campos, n) in resumo.items():
        print(
            f'{locale:6} nome {len(campos["name"])}/30, subtítulo {len(campos["subtitle"])}/30, '
            f'promocional {len(campos["promotional_text"])}/170, '
            f'palavras-chave {len(campos["keywords"])}/100 '
            f'({len(campos["keywords"].encode("utf-8"))} bytes), '
            f'descrição {len(campos["description"])}/4000, '
            f'novidades {len(campos["release_notes"])}/{LIMITE_NOVIDADES}, {n} capturas'
        )
    notas = textos['metadata/review_information/notes.txt']
    print(f'notas da revisão {len(notas)}/{LIMITE_NOTAS}; categorias '
          + ', '.join(CATEGORIAS.values()))
    if args.verificar:
        print('Ficha da App Store válida (nada foi escrito).')
        return
    saida = args.saida.resolve()
    escrever(saida, textos, imagens)
    print(f'Ficha escrita em {saida}: {len(textos)} arquivos de texto, {len(imagens)} capturas.')


if __name__ == '__main__':
    main()
