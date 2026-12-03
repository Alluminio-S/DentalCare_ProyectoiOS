# DentalCare — Proyecto Final SwiftUI

App para que la Dra. Martha lleve el registro de sus pacientes de ortodoncia:
expediente, citas, fotos de progreso y control de adeudos.

## Cómo abrirlo
1. Descomprime la carpeta.
2. Doble clic en `DentalCare.xcodeproj`.
3. Elige un simulador (iPhone) y presiona ▶︎ (Cmd + R).
4. Contraseña: **1234**
5. La primera vez la app está vacía: en la pestaña **Pacientes** puedes tocar
   "Cargar pacientes de ejemplo" para ver la app con datos.

> Si Xcode marca un error de firma (Signing), entra al proyecto → pestaña
> *Signing & Capabilities* → elige tu Team (tu Apple ID).

## Estructura
```
DentalCare/
├── DentalCareApp.swift   (inicio de la app + SwiftData)
├── Models/       Paciente, Movimiento (consultas/abonos), FotoProgreso
├── Views/
│   ├── LoginView, HomeView (TabView)
│   ├── Tabitems/ InicioView, PacientesView, AgendaView, AdeudosView
│   └── Pacientes/ PacienteDetalleView, PacienteFormView, MovimientoFormView,
│                  ProximaCitaView, HistorialPagosView, GaleriaFotosView, FotoDetalleView
├── Components/   12 componentes reutilizables
├── Config/       Formato (dinero/fechas), Estilos (modificadores), DatosEjemplo (mock)
└── Assets.xcassets  (5 colores de la paleta, logo e ícono)
```

## Cómo cumple cada requerimiento
| Requerimiento | Dónde |
|---|---|
| NavigationStack con 3+ vistas conectadas | Pacientes → Expediente → Historial de pagos / Galería → Foto |
| Detalle desde una lista | `PacientesView` (List) → `PacienteDetalleView` |
| Flujo modal | `.sheet`: Nuevo paciente, Editar, Registrar consulta/abono, Próxima cita |
| 3+ componentes reutilizables | `PacienteCardView`, `CampoTexto`, `BotonPrincipal`, `EncabezadoView`, `TarjetaResumen`, `EtiquetaEstado`, `AvatarIniciales`, `FilaDato`, `FilaMovimientoView`, `FotoMiniatura`, `TituloSeccion`, `EstadoVacio` |
| Text e Image | En todas las vistas (SF Symbols, logo y fotos) |
| TextField | `CampoTexto` (nombre, teléfono, montos, notas) + `SecureField` en el login |
| Button | `BotonPrincipal`, botones de la barra y del encabezado |
| Toggle | Tratamiento activo, Pagó completo, Agendar cita |
| Picker | Filtro de pacientes, tipo de tratamiento, Consulta/Abono |
| Otros controles | `DatePicker` (calendario), `PhotosPicker` |
| VStack / HStack / ZStack | En todas las vistas; ZStack en login, tarjeta de total y lista |
| List / ScrollView | `List` en Pacientes e Historial; `ScrollView` en Inicio, Agenda, Adeudos, Detalle |
| Paleta de 5 colores | `scooter`, `alabaster`, `heather`, `blueLagoon`, `sapphire` (ver `Config/Estilos.swift`) |
| @State | Todos los formularios, filtros, buscador y hojas modales |
| Extra | SwiftData guarda los datos en el teléfono (no hay API REST) |
