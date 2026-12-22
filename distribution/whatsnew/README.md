# Notas da versão (Google Play)

O texto de "O que há de novo" que o workflow **Android: Play Store** envia
junto com cada versão. Um arquivo por idioma da ficha da loja
(`whatsnew-<idioma>`), até 500 caracteres. Atualize antes de cada envio.

Há notas em seis idiomas: `pt-BR`, `en-US`, `es-419`, `fr-FR`, `de-DE` e
`it-IT`. O workflow e o `tool/play_promover.py` enviam todos os arquivos
`whatsnew-*` desta pasta, e a API recusa notas num idioma que a ficha da
Play Store não tem.

As "Novidades desta versão" da App Store usam estes mesmos textos (workflow
**iOS: ficha da App Store**): não cite o Android nem a Play Store neles.
