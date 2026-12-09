import 'loja.dart';
import 'loja_stub.dart' if (dart.library.io) 'loja_lojas.dart' as impl;
import 'progresso.dart';

/// Google Play no Android e App Store no iPhone; null no resto (web,
/// testes no computador).
ServicoDeLoja? criarLojaDasLojas(Progresso progresso) =>
    impl.criarLojaDasLojas(progresso);
