# Data sources

The repo ships with a small hand-built sample dataset (`setup/02_sample_data.sql`)
so the queries run out of the box. Every sample table is modelled on a real,
openly licensed dataset that a New Zealand council actually holds. To run these
queries against real data, load the layers below into the matching tables.

Everything is kept in **NZGD2000 / NZTM2000 (EPSG:2193)**, the projection LINZ
and Christchurch City Council publish in. It is metric, so distances in
`ST_DWithin` and `ST_Buffer` are in metres with no reprojection needed.

## LINZ Data Service (data.linz.govt.nz)

Licensed CC BY 4.0. The property and address layers require accepting an extra
licence because they contain personal information.

| Sample table | Real layer | LINZ layer ID |
|---|---|---|
| `parcel` | NZ Primary Parcels | 51571 |
| `address` | NZ Addresses | 53353 |
| `building` | NZ Building Outlines | 101290 |
| `suburb` | NZ Suburbs and Localities | 113764 |

Road parcels, if you want them separately, are NZ Primary Road Parcels
(layer 50796).

## Christchurch City Council Open Data Portal

Portal: opendata-christchurchcity.hub.arcgis.com. Service endpoint:
`https://gis.ccc.govt.nz/arcgis/rest/services/OpenData`. Data is served as Esri
MapServer, Feature Service and OGC WFS, all of which GDAL / ogr2ogr can read
straight into PostGIS.

| Sample table | CCC Open Data category |
|---|---|
| `proposed_cycleway` | Transportation |
| `proposed_designation` | District Plan |
| `road_segment` | Transportation |
| `bus_stop` | Transportation |
| `fire_hydrant` | Utilities (three waters) |
| `park`, `reserve`, `playground`, `street_tree` | Green Assets / Recreation |
| `flood_overlay` | District Plan (High Flood Hazard Management Area) |
| `heritage_area` | District Plan / Heritage |
| `school_zone` | District Plan / administrative (see note) |

Notes:

- The **High Flood Hazard Management Area** is a genuine Christchurch District
  Plan overlay, which is what query 04 is built around.
- `building_consent` and `resource_consent` are modelled on council consent
  registers. Point locations and dates in the sample are invented; real consent
  data is available through council records rather than the open spatial portal.
- School enrolment zones are published nationally by the Ministry of Education
  and can be loaded into `school_zone`.

## Loading real data with ogr2ogr

Example, pulling a WFS layer straight into the `parcel` table shape:

```bash
ogr2ogr -f PostgreSQL \
  PG:"dbname=council" \
  "WFS:https://gis.ccc.govt.nz/arcgis/services/OpenData/.../MapServer/WFSServer" \
  -t_srs EPSG:2193 \
  -nln parcel
```

Adjust the layer path and target table per dataset. LINZ layers can be exported
from the LINZ Data Service directly as GeoPackage or Shapefile in EPSG:2193, then
loaded with `ogr2ogr` or `shp2pgsql` the same way.
