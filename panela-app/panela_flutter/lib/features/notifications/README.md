# feature: notifications

Esqueleto MVVM (feature-first) — ainda não implementado.

```
notifications/
  data/            # services/repositories que falam com a API .NET
  presentation/
    viewmodels/    # ChangeNotifier (estado + lógica da tela)
    screens/       # Widgets de tela (View), consomem o viewmodel via provider
    widgets/       # Widgets específicos desta feature (não compartilhados)
```
