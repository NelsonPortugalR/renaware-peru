/* =====================================================================
   Flash Digital Navideño (2026-12-17)
   ---------------------------------------------------------------------
   Lista oficial de Rena Ware del Perú, vigente del 17 al 30 de diciembre
   de 2026: 5 flash (códigos 389800, 389900, 390100, 390200 y 390300).
   Todos llevan King Cooker 12 L + Botella Filtrante Rena Ware, más el
   Juego Gourmet (#01), el Chef I (#02), el Chef II (#03), el Asador de
   6 Litros + Rena Signature 3.5 L (#04) o Saucier + Saucepan + Tabla de
   cortar & cuchillo Santoku (#05).
   Fuente: «2026-12-17 Flash Digital Navideño - COMPLETO.pdf» (cronograma
   y cuadro de comisiones), que adjuntó Nelson el 18/12/2026.
   · listas_precios: la lista, con las reglas de los Flash anteriores
     (contado, crédito, autocompra; se mezcla con otras listas). Se cargó
     el 18/12 con «En la web» apagado y se prendió ese mismo día, al subir
     las fotos (lo pidió Nelson). Volver a correr este archivo no cambia
     «En la web» de una lista que ya existe.
   · productos: nombre «Flash #NN · A + B + C», categoría «Flash #NN»,
     grupo (el producto que cambia, para los filtros y las categorías de
     la web), componentes y regalo: «Juego de Bowls 3 piezas», que trae el
     catálogo de Nelson en los cinco (el PDF oficial no nombra regalo).
   · Fotos: promociones/<código>.webp, de «FLASH DIGITAL NAVIDEÑO.pdf»
     (el catálogo de Nelson, una página por flash, sin los precios).
   · Los nombres de los componentes ya estaban en pieza_alias; piezas_clave
     se recalcula solo para lo que cambia.
   Este repositorio es público: aquí NO van los puntos ni el valor
   comisionable. Están en la base y salen del cuadro de comisiones de la
   lista oficial; este archivo no toca esas columnas.
   Se puede volver a correr. Solo datos: no cambia tablas ni funciones.
   ===================================================================== */

insert into public.listas_precios (id, nombre, orden, activa, vigente_desde, vigente_hasta, permite_contado, permite_credito, permite_autocompra,
                                   solo_terceros, se_mezcla, sin_puntos, exenta_minimos, web)
values ('flash-navideno', 'Flash Digital Navideño', 4, true, '2026-12-17', '2026-12-30', true, true, true, false, true, false, false, true)
on conflict (id) do update set nombre = excluded.nombre, vigente_desde = excluded.vigente_desde, vigente_hasta = excluded.vigente_hasta, activa = excluded.activa;

insert into public.productos (lista_id, codigo, nombre, categoria, orden, precio, grupo, regalo, componentes) values
  ('flash-navideno', '389800', 'Flash #01 · KING COOKER 12 L + JUEGO GOURMET 17 PIEZAS + BOTELLA FILTRANTE RENA WARE', 'Flash #01', 1, 7499, 'Juego Gourmet 17 piezas', 'Juego de Bowls 3 piezas', array['KING COOKER 12 L', 'JUEGO GOURMET 17 PIEZAS', 'BOTELLA FILTRANTE RENA WARE']),
  ('flash-navideno', '389900', 'Flash #02 · KING COOKER 12 L + JUEGO CHEF I 7 PIEZAS + BOTELLA FILTRANTE RENA WARE', 'Flash #02', 2, 4439, 'Juego Chef I', 'Juego de Bowls 3 piezas', array['KING COOKER 12 L', 'JUEGO CHEF I 7 PIEZAS', 'BOTELLA FILTRANTE RENA WARE']),
  ('flash-navideno', '390100', 'Flash #03 · KING COOKER 12 L + JUEGO CHEF II 7 PIEZAS + BOTELLA FILTRANTE RENA WARE', 'Flash #03', 3, 4439, 'Juego Chef II', 'Juego de Bowls 3 piezas', array['KING COOKER 12 L', 'JUEGO CHEF II 7 PIEZAS', 'BOTELLA FILTRANTE RENA WARE']),
  ('flash-navideno', '390200', 'Flash #04 · KING COOKER 12 L + ASADOR DE 6 LITROS + RENA SIGNATURE - 3.5 L + BOTELLA FILTRANTE RENA WARE', 'Flash #04', 4, 4059, 'Asador de 6 Litros', 'Juego de Bowls 3 piezas', array['KING COOKER 12 L', 'ASADOR DE 6 LITROS', 'RENA SIGNATURE - 3.5 L', 'BOTELLA FILTRANTE RENA WARE']),
  ('flash-navideno', '390300', 'Flash #05 · KING COOKER 12 L + SAUCIER 1.75 L + SAUCEPAN 2.5 L + TABLA DE CORTAR & CUCHILLO SANTOKU + BOTELLA FILTRANTE RENA WARE', 'Flash #05', 5, 3489, 'Saucier y Saucepan', 'Juego de Bowls 3 piezas', array['KING COOKER 12 L', 'SAUCIER 1.75 L', 'SAUCEPAN 2.5 L', 'TABLA DE CORTAR & CUCHILLO SANTOKU', 'BOTELLA FILTRANTE RENA WARE'])
on conflict (lista_id, codigo) do update set nombre = excluded.nombre, categoria = excluded.categoria, orden = excluded.orden, precio = excluded.precio, grupo = excluded.grupo, regalo = excluded.regalo, componentes = excluded.componentes;

update public.productos p
   set piezas_clave = (select array_agg(distinct a.clave) from unnest(p.componentes) c join public.pieza_alias a on a.alias = public.norm_txt(c))
 where p.lista_id = 'flash-navideno'
   and p.piezas_clave is distinct from (select array_agg(distinct a.clave) from unnest(p.componentes) c join public.pieza_alias a on a.alias = public.norm_txt(c));
