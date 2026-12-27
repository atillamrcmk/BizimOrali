-- İl ve ilçe referans tabloları.
-- Birincil anahtarlar UUID değil doğal anahtardır: il için plaka kodu, ilçe için
-- kaynak veri kümesinin kararlı kimliği. Referans veri olduğundan bu daha okunaklıdır.
create table public.cities (
  id smallint primary key check (id between 1 and 81),
  name text not null unique,
  plate_code smallint not null unique check (plate_code between 1 and 81),
  slug text not null unique,
  latitude double precision not null check (latitude between 35 and 43),
  longitude double precision not null check (longitude between 25 and 46),
  is_active boolean not null default true,
  check (id = plate_code)
);

create table public.districts (
  id integer primary key,
  city_id smallint not null references public.cities (id),
  name text not null,
  slug text not null,
  is_active boolean not null default true,
  unique (city_id, slug),
  -- Bileşik yabancı anahtarların hedefi: "ilçe gerçekten bu ile mi ait?"
  unique (id, city_id)
);
-- Mahalle/köy desteği ileride districts(id)'ye bağlı bir `neighborhoods` tablosuyla eklenir.
