import 'admob_stub.dart' if (dart.library.io) 'admob_sdk.dart' as impl;
import 'anuncios.dart';

/// A entrega do Google AdMob no Android e no iPhone; null no resto (web,
/// testes no computador).
EntregaDeAnuncios? criarEntregaAdMob() => impl.criarEntregaAdMob();
