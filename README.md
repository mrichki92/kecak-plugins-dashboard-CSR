# Kecak Dashboard CSR Userview Plugin

Adds a **Dashboard CSR** Userview menu that plots saved Geolocation form values as Leaflet map pins.

## Build

Requires Java 11+, Maven, and npm.

```powershell
mvn clean package
```

The plugin bundle is created under `target/`.

## Configure

1. Install the generated plugin JAR in Kecak.
2. Add **Dashboard CSR** to a Userview.
3. Select the form in the current app and the Geolocation field to display.
4. Optionally select an **Audit trail datalist** to show its configured visible columns in a table below the map.
5. Set the Userview permissions to limit who may view the location and datalist records.

The selected form maps to its `app_fd_<form table name>` database table, and the selected field maps to its `c_<field id>` column. The plugin reads the Geolocation JSON values and displays valid `latitude` and `longitude` pairs. Marker popups show the saved address and detail when present.

The audit table uses the selected datalist's visible columns, labels, and configured order, and loads 10 rows per page through the Kecak datalist API. Its typography and foreground colors inherit from the active Userview theme, with responsive table and numbered pagination layout. The map displays all valid location rows in the selected form table. Configure Userview and datalist permissions to limit access to sensitive data. The map uses OpenStreetMap tiles and includes attribution; internet access and compliance with the OpenStreetMap tile usage policy are required.
