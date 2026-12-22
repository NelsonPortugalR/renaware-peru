/* =====================================================================
   Productos adicionales (2026-12-22)
   ---------------------------------------------------------------------
   Lo pidió Nelson: «una página que diga productos adicionales, donde
   podrán ver productos, no precios, porque no se venden; ahí más que nada
   para tener foto y video, no precios ni puntos».

   No es una lista de precios (la web pública, el formulario de registro y
   el test del Nivel 0 usan toda lista vigente de listas_precios): es una
   fila propia de site_config, «vitrina», que el portal lee como un
   catálogo más. Va aparte de la fila «rena-ware» porque el panel guarda
   esa fila entera cada vez (guardar_config_tok): así un panel abierto con
   datos viejos no pisa la lista de adicionales.

   · nombre: el del botón del menú. titulo: el nombre largo (el filtro del
     panel). nota: el aviso que va arriba de la página.
   · items: {codigo, orden, nombre, busca, detalle, foto, activo}.
       codigo  «vt-…», fijo: con él se guardan su foto y su video.
       busca   otras palabras con las que se encuentra (el nombre oficial).
       detalle una línea bajo el nombre, en la ficha (opcional).
       foto    un archivo de promociones/ sin «.webp» (opcional).
       activo  false lo esconde sin borrarlo.
   · La foto y el video de cada uno se suben en el panel (Admin → Imágenes
     y Admin → Videos, botón «Productos adicionales») y quedan, como los de
     cualquier producto, en la fila «rena-ware»: imagenes[codigo] y
     videos[codigo].
   · El asesor ve cada producto cuando ya tiene foto o video; con vista
     completa se ven todos.
   · «adicionales» (listas_precios) es otra cosa: la lista de Rena Ware de
     productos con descuento que acompañan a un especial.

   Se puede volver a correr: si la fila ya existe, no la cambia.
   Solo datos: no cambia tablas ni funciones.
   ===================================================================== */

insert into site_config (id, data, updated_at)
select 'vitrina', $json${
  "nombre": "Adicionales",
  "titulo": "Productos adicionales",
  "nota": "No se venden por separado: llegan con una promoción, de regalo o como premio. Aquí tienes sus fotos y videos.",
  "items": [
    {"codigo": "vt-joyita-1l",     "orden": 1, "nombre": "Joyita 1 L",                         "busca": "nueva joyita edición limitada"},
    {"codigo": "vt-juego-bowls",   "orden": 2, "nombre": "Juego de Bowls 3 piezas",            "busca": "bowl bol boles"},
    {"codigo": "vt-tabla-santoku", "orden": 3, "nombre": "Tabla de cortar y cuchillo Santoku", "busca": ""},
    {"codigo": "vt-medidoras",     "orden": 4, "nombre": "Tazas y cucharas medidoras",         "busca": ""},
    {"codigo": "vt-tazas-cafe",    "orden": 5, "nombre": "Tazas de café",                      "busca": "juego de tazas de café 2 piezas"},
    {"codigo": "vt-mini-cafetera", "orden": 6, "nombre": "Mini cafetera 1.3 L",                "busca": "cafetera francesa mini chocolatera"},
    {"codigo": "vt-botella-acero", "orden": 7, "nombre": "Botella de acero",                   "busca": "botella de acero inoxidable 1 L"},
    {"codigo": "vt-juego-servir",  "orden": 8, "nombre": "Juego de servir de 3 piezas",        "busca": "juego de 3 piezas para servir"}
  ]
}$json$::jsonb, now()
where not exists (select 1 from site_config where id = 'vitrina');

/* ---------------------------------------------------------------------
   Para más adelante (no forman parte de esta carga):

   -- Agregar un producto (solo si su código no está ya)
   update site_config
      set data = jsonb_set(data, '{items}', (data->'items') || jsonb_build_object(
                   'codigo', 'vt-<clave>', 'orden', jsonb_array_length(data->'items') + 1,
                   'nombre', '<Nombre>', 'busca', '')),
          updated_at = now()
    where id = 'vitrina' and not (data->'items') @> '[{"codigo": "vt-<clave>"}]';

   -- Cambiar el nombre del botón
   update site_config set data = jsonb_set(data, '{nombre}', to_jsonb('<Nombre nuevo>'::text)), updated_at = now()
    where id = 'vitrina';

   -- Esconder un producto sin borrarlo (su foto y su video quedan guardados)
   update site_config s
      set data = jsonb_set(s.data, array['items', (i.pos - 1)::text, 'activo'], 'false'::jsonb), updated_at = now()
     from (select ordinality as pos from site_config c, jsonb_array_elements(c.data->'items') with ordinality e
            where c.id = 'vitrina' and e.value->>'codigo' = 'vt-<clave>') i
    where s.id = 'vitrina';
   --------------------------------------------------------------------- */
