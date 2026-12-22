# Precios y Promociones · Rena Ware Perú

El portal de precios del equipo: Lista General, Tienda en Línea, los especiales
del período, **Repuestos** y **Servicios**, más los **productos adicionales**
(los que no se venden: solo su foto y su video), el buscador maestro y el
simulador de puntos. Cada producto muestra el precio al cliente y el del asesor,
las cuotas, el puntaje, la ganancia de la venta y la del equipo, y se comparte
como cotización o como video por WhatsApp.

Publicado en **https://renaware-peru.nelson1614.workers.dev** (Worker de
Cloudflare con archivos estáticos). Cada push a `main` publica solo.

## Qué hay aquí

| Archivo | Qué es |
|---|---|
| `index.html` | Todo el portal: una sola página, React desde CDN, sin compilar. |
| `promociones/` | Fotos por código: especiales (`382000.webp`), repuestos (`30104.webp`), servicios (`sv-*.webp`) y los equipos de cada sección de Repuestos (`eq-*.webp`). La web pública también toma de aquí las de repuestos y especiales. |
| `worker.js` | El Worker solo responde `/geo` (la ubicación aproximada de la conexión, para Estadísticas); los archivos no pasan por él. |
| `_redirects` | Manda `/admin` al mismo `index.html` para que abra el panel. |
| `_headers` | Que ningún buscador indexe el portal. |
| `.assetsignore` | Lo que no se publica: `sql/`, `pruebas/`, este archivo, la configuración. |
| `wrangler.jsonc` | Configuración del Worker: el sitio es la raíz del repo. |
| `sql/` | Cada cambio hecho en la base para este módulo, en orden. `*_PENDIENTE_*` aún no se corre. |
| `pruebas/` | Prueba de comportamiento en Chromium real, sin internet. |

## De dónde salen los datos

Todo lo que cambia seguido vive en Supabase (`kiexpdaaoegbtesqmaff`), no en este
repo. El portal solo **lee** catálogos; lo que se cambia pasa por funciones que
validan la sesión.

- **Listas y productos**: `v_listas_vigentes` y `productos`. En Repuestos,
  `productos.grupo`, `subgrupo` y `nombre_catalogo` ordenan la lista como el
  catálogo en PDF; `nombre` y `categoria` son de la lista oficial y no se tocan
  (los usan Reparaciones y la web pública).
- **Servicios**: `cot_servicios` (soldadura, limpieza, pulido, cocina), con
  precio al cliente y precio de asesor. No es una lista de `listas_precios` a
  propósito: la web, el formulario de registro y el test del Nivel 0 usan toda
  lista vigente.
- **Grupos**: `cot_grupos` trae la nota de cada grupo, la familia que junta
  varios grupos en un mismo filtro («Filtros de agua») y los productos de otra
  lista que también se muestran ahí (los cartuchos de la Lista General dentro de
  su equipo). Una lista con grupos en esta tabla se muestra como catálogo:
  secciones, filas con el precio a la vista y ficha corta, sin cuotas ni puntos.
  «Pulido · Tradicional» y «Pulido · Zylstra» son variantes de la sección
  «Pulido»: una fila por pieza con un precio por variante.
  `cot_grupos.equipo` es la foto del equipo de la sección (`[{foto, w, h,
  nombre}]`): una va al costado del título; dos o tres (modelos o
  generaciones), en fila bajo el título con su nombre. `cot_grupos.fotos` es
  otra cosa: los modelos que atiende un servicio (las cuatro cocinas), y ahí las
  filas van sin foto propia.
- **Productos adicionales**: fila `vitrina` de `site_config` (el nombre de la
  página, su aviso y sus productos). Tampoco es una lista de `listas_precios`.
  Ver «Productos adicionales».
- **Fotos, videos, puntaje extra, premios, mensajes**: fila `rena-ware` de
  `site_config`, que se edita desde el panel de administración.
- **Asesores**: la base del equipo. Se entra con el DNI (desde el 12/11/2026): la persona tiene que estar activa en la base del equipo con su DNI (el celular no hace falta). La pestaña dice a quién le falta el DNI y permite invitar, con DNI, a alguien que no está en el equipo.

- **Uso**: `eventos`. La página guarda cada evento en una cola del equipo
  (`rw_eventos_v1`) y los manda en lotes con `registrar_eventos`: si no hay
  señal o el celular cierra la página, salen en la próxima visita, sin
  repetirse (cada uno lleva su id) y con la hora en que pasaron. Tipos:
  `sesion_inicio`, `visita` (una por carga, con el equipo, su id
  `rw_equipo_v1` y la ubicación aproximada de `/geo`), `sesion_fin`, `latido`
  (minutos de uso), `ver_lista`, `ver_producto`, `buscar`, `cotizacion` y
  `video` (en dos tiempos: `fase: abre` al abrir WhatsApp y el resultado al
  volver, con el mismo `envio`), `ver_video`, `simulador`, `comparador`,
  `tutorial` y `error`. Se ve en **Admin → Estadísticas**
  (`admin_estadisticas`): período, «Sin mí» (sin las cuentas de
  `actividad_internos`), cifras contra el período anterior, posibles cuentas
  compartidas, uso por día, horario, día × hora, semanas, envíos, embudo,
  personas (con sus equipos y lugares, y en CSV), ubicación, equipos,
  contenido, fallas, las que ya no entran y últimos movimientos.

## Listas de especiales en el menú

Toda lista que no es de las fijas es un especial: su botón dice «ESPECIAL» y
hasta qué día vale. Cada una puede tener sus colores con una regla
`.lista-btn.esp.lst-<clave>` (al final de `ESTILOS`): Navidad Mágica va en
verde con borde dorado, sello rojo y copos de nieve; Especiales para Compartir,
en amarillo y azul como sus volantes; Flash Navideño (desde el 18/12/2026),
clara con borde rojo y sello verde, y roja llena cuando está elegida, para no
confundirse con Navidad Mágica. Una lista nueva sale naranja hasta que se le
den los suyos. El orden del menú es `ORDEN_LISTAS` y el nombre corto,
`ETIQUETA_CORTA`; la carga de cada lista está en `sql/` (sin puntos ni valor
comisionable).

## Productos adicionales

Los productos que no se venden: llegan con una promoción, de regalo o como
premio (la Joyita 1 L, el Juego de Bowls, la tabla con cuchillo Santoku…). La
página «Adicionales» es para **tener su foto y su video**: no muestra precios,
cuotas, puntos ni cotización (lo pidió Nelson el 22/12/2026).

- **No es una lista de precios.** En el código se llama `vitrina` (la clave
  de la lista, `esVitrina`, los códigos `vt-…`). `adicionales` es otra cosa:
  la lista de Rena Ware de productos con descuento que acompañan a un
  especial.
- **Datos**: fila `vitrina` de `site_config`: `nombre` (el botón del menú),
  `titulo` (el nombre largo: es el filtro del panel), `nota` (el aviso de
  arriba) e `items` (`codigo`, `orden`, `nombre`, `busca`, `detalle`, `foto`,
  `activo`). Va aparte de la fila `rena-ware` porque el panel guarda esa fila
  entera: un panel abierto con datos viejos no pisa la lista. Cómo agregar un
  producto, cambiar el nombre de la página o esconder uno:
  `sql/20261222_productos_adicionales.sql`.
- **Foto y video**: se suben en Admin → Imágenes y Admin → Videos, con el
  filtro «Productos adicionales», y quedan en la fila `rena-ware` con el
  código del producto, como los de cualquier otro.
- **Quién los ve**: el asesor ve cada producto cuando ya tiene foto o video,
  y el botón del menú cuando hay al menos uno. Con vista completa se ven
  todos; al que le falta algo, su ficha lo dice y lleva al panel («Subir
  foto», «Subir video»), que abre en su pestaña y con su filtro.
- **Mosaico y ficha**: `VitrinaTile` («Ver foto» o «Ver video»; este abre la
  ficha con el video ya puesto) y `VitrinaModal` (la foto grande, «Ver video»
  y «Enviar video», igual que en un producto con precio).
- **Menú**: va después de las listas de precios y antes de Repuestos. Seis
  botones caben en dos filas en el celular; con siete (vista completa y dos
  especiales) son tres.

## Sesión

Quien entró con su DNI se queda dentro: el equipo guarda la sesión
(`rw_sesion_v1`) y lo último que se supo de la persona (`rw_sesion_datos_v1`),
pasa de inmediato y la sesión se confirma por detrás. Solo se vuelve a pedir el
DNI si la base dice que la sesión ya no vale o si la persona cierra sesión; una
falla de la red no saca a nadie (se reintenta sola). Safari en iPhone puede
borrar lo guardado tras varios días sin abrir el portal: eso no se controla
desde la página.

## Inicial y crédito

La inicial abre en el 10 % del precio de cliente y no se recalcula al pasar a
Autocompra: en autocompra la inicial es, y como mínimo, el 10 % del precio de
cliente (no del precio de autocompra). Se
cambia tocando el monto y se confirma con **OK** (o Intro); lo que se pone en
Contado vale en Crédito y al revés, hasta el tope que deja el saldo mínimo por
financiar, y vuelve al 10 % al cerrar la ficha. Las reglas
vienen de `reglas_credito` (saldo mínimo a financiar, cuota mínima, inicial
mínima): hay crédito cuando el precio menos la inicial mínima alcanza el saldo
mínimo; si no, la ficha dice «Solo al contado» y por qué.

**Redondeo.** Lo del cliente sale como en las listas oficiales de Rena Ware:
la inicial (10 %) y cada cuota (saldo × factor, más el gasto mensual) al sol
más cercano. **En autocompra va hacia arriba, al sol entero** (lo pidió Nelson
el 22/12/2026: «si no, faltan céntimos; es mejor que sobren»): el precio de
autocompra (`solArriba` sobre `productos.precio_asesor`, que trae céntimos) y
cada cuota de quien se autocompra, calculada sobre ese precio ya redondeado
menos la inicial. «Menos tu descuento» es lo que queda (precio de cliente −
precio de autocompra). Qué plazos se ofrecen lo sigue decidiendo la cuota al
sol más cercano contra la cuota mínima. El precio de asesor de un repuesto es
el de la lista oficial y va tal cual. El catálogo que guarda el equipo pasó a
`rw_catalogo_v3`, para que no vuelva a salir un precio guardado con el
redondeo anterior.

## Cotización

«Compartir cotización» arma una imagen PNG dibujada en un lienzo (sin
bibliotecas). **Siempre mide 1080 × 1350** (4:5, el formato vertical que
WhatsApp muestra entero en el chat), igual para la lista general que para un
especial, y **lleva lo que se está viendo**: con «Contado», el precio, la
inicial y el saldo; con «Crédito», la inicial y todas las cuotas. Arriba, junto
a la fecha, va **quién atiende**: el nombre y el celular de la sesión (el
celular solo si lo tiene en la base; el DNI no se muestra nunca).

En autocompra suma el descuento o, al crédito, la cuota del cliente tachada
junto a la del asesor y abajo el **ahorro** en el plazo elegido (el «Total
ahorro» de la ficha); no lleva puntos ni premios. El rótulo junto al código
va solo en autocompra y en «Precio Asesor».

La letra es grande para que se lea en el chat sin abrir la imagen; si el
contenido es mucho, se reduce un poco antes que achicar la foto. En un
especial todo va más apretado para darle sitio a la foto: se le quita la franja
de arriba (el número y el descuento ya van en el nombre), los productos se
recortan al ras y se agrandan sobre su mismo fondo, y **la franja del regalo va
debajo como imagen, de lado a lado** (el regalo ya no se escribe). Una foto sin
franjas (una composición cuadrada) va entera.

**Un repuesto dice de qué equipo es** (6/12/2026): bajo la cabecera, una
franja con la foto del equipo (de `cot_grupos.equipo`, sin su margen blanco) y
«REPUESTO PARA / Aqua Nano CTU-500 / Filtro de agua». En un grupo con varios
modelos va el del repuesto si su subgrupo o su nombre lo dice («Aqua CK II
5000», «Modelo nuevo», «2da generación: Aero Quattro+» → «Aero Quattro+ ·
Purificador de aire · 2da generación»); si no, van las fotos de todos. Las
asas y perillas dicen «Ollas y sartenes Rena Ware». Sin foto de equipo (Door
openers) y en los servicios no hay franja.

La imagen se prepara sola apenas cambia algo, para que el celular abra sus
opciones en el mismo toque; si el celular se niega (pasó mucho rato desde el
toque), dice «La imagen ya está lista. Tu celular pide un toque más:» sobre el
botón «Enviar la imagen». Los datos de la imagen quedan en `window.__cotizacion`
(lo usan las pruebas).

## Video

«Enviar video» baja el archivo una vez y lo guarda en el celular (Cache
Storage, hasta 12 videos o 160 MB), con barra de avance. Con wifi o en
computadora se adelanta la bajada al abrir la ficha. Si la bajada demoró tanto
que el celular ya no deja compartir, el aviso dice «El video ya bajó. Tu
celular pide un toque más:» y trae su propio botón grande, «Enviar el video»
(antes decía «Toca «Enviar» otra vez» y el botón se llamaba de otra forma); nunca
manda solo el texto. Si falla o el navegador no adjunta archivos, ofrece el
enlace por WhatsApp. Mientras baja dice cuánto falta. Si la asesora cierra la ficha
antes de que termine, queda un aviso abajo («Tu video está listo · Enviar por
WhatsApp»); si cancela las opciones de compartir, se le dice dónde buscar
WhatsApp y se le ofrece el enlace.

**Opera en Android** abre las opciones de compartir pero no adjunta el archivo:
a WhatsApp le llega solo el texto (falla conocida de Opera). Ahí la página no
comparte: explica qué pasa y ofrece «Abrir en Chrome», que abre el portal en
Chrome con la misma sesión (un traspaso de un solo uso, `traspaso_crear_asesor`,
que llega por `?traspaso=`), y además «Guardar la imagen» (cotización) o
«Enviar el enlace» (video). En Opera tampoco se adelanta la bajada de videos.
El registro de uso nombra el navegador de verdad (Opera, Samsung, Huawei, Edge,
Xiaomi, Facebook, Instagram), que antes salía como «Chrome».

**Al subir un video (Admin → Videos).** La asesora lo baja entero cada vez que
lo comparte, casi siempre con datos. Antes de subir uno de más de 5 MB, el panel
lo lee en el equipo (duración y tamaño de la imagen) y, si pesa más de 10 MB o
en 720p pesaría menos de tres cuartas partes, avisa antes de subirlo: cuánto
tarda en bajarlo una asesora con señal floja (1,32 Mbps, la que tuvo una el
21/11/2026), cuánto pesaría en 720p (WhatsApp manda los videos en 720p como
máximo) y cómo comprimirlo. El botón a mano es «No subir»; también está «Subir
igual». El peso en 720p se calcula con lo que pesaron 21 videos comprimidos el
23/11/2026 en H.264 (≈ 1,4 Mbps a 1280 × 720, menos en tamaños chicos): con ese
cálculo se habrían aligerado justo los 7 que bajaron más de una cuarta parte.

## Tutorial

Ya no arranca solo (desde el 20/11/2026): se abre con «Ver tutorial» (arriba,
junto a la fecha de la lista, y en el menú de la cuenta). Es un recorrido de 17
pasos: listas, buscador, abrir un producto, video, precio al contado, puntos y
ganancia, cuotas, subir la inicial (la sube de verdad y dice cuánto baja la
cuota), autocompra (para ti o para un afiliado), sus puntos y el Empiece Ya,
compartir la cotización, una promoción vigente, un repuesto (con su precio de
asesor) y los servicios. Lo que abre el recorrido no cuenta como uso. Se puede
saltar en cualquier paso. Usa un producto de la Lista General que tenga video
y crédito, el primer especial de la promoción que dura más y la primera pieza
propia de Repuestos; si una parte no está (un producto sin video), ese paso
se salta.

## Fotos

Las fotos tienen dos caminos y gana el primero que exista:

1. La URL que el panel guardó en `site_config.imagenes[codigo]` — las que se
   suben desde **Admin → Imágenes**, al bucket público `imagenes`.
2. `promociones/<codigo>.webp` de este repo (en servicios, `<foto>.webp`).

Un producto adicional no tiene foto en el repo, salvo que su fila diga `foto`:
vale la que se suba en el panel, con su código `vt-…`.

## Cambiar precios

- **Lista general, tienda y especiales**: se cargan en la base desde la lista
  oficial (lo hace el chat de precios).
- **Repuestos**: Admin → Imágenes → Repuestos → «Precio cliente»
  (`set_precio_repuesto_tok`). El precio de asesor viene de la lista oficial.
- **Servicios**: Admin → Imágenes → Servicios → «Precio cliente» y «Precio
  asesor» (`cot_servicio_guardar`). Si un servicio no tiene precio de asesor, su
  ficha muestra solo el del cliente.

Este repositorio es público: aquí no se guardan precios de asesor, puntos ni
valores comisionables. Los datos de `pruebas/datos.json` usan cifras inventadas.

## Pruebas

```
node pruebas/prueba.js            # todo (unos 4 minutos; 709 verificaciones)
SOLO=servicios node pruebas/prueba.js
SOLO=inicial,cotizacion,video,permanencia node pruebas/prueba.js
node pruebas/prueba.js capturas/  # además deja capturas
```

Necesita Playwright (`npm i playwright` dentro de `pruebas/`, o el que ya trae
el entorno). Si hay ffmpeg, la parte del panel arma un video 4K de 2 s (WebM,
que el Chromium de las pruebas sí lee) para probar el aviso de video pesado; sin
ffmpeg, esa parte se salta. No sale a internet: React va en `pruebas/vendor/`, y la base es un
Supabase simulado (`pruebas/simulador.js`) que rechaza cualquier escritura
directa a una tabla; si la página lo intenta, la prueba falla.
