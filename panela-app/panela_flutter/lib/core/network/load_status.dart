/// Estado genérico de carregamento usado pelos `ChangeNotifier` que buscam
/// dado da API (grupos, despesas, saldos...). Mantém os viewmodels sem
/// precisar reinventar o mesmo enum em cada feature.
enum LoadStatus {
  loading,
  loaded,
  error,
}
