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
4. Set the Userview permissions to limit who may view the location data.

The selected form maps to its `app_fd_<form table name>` database table, and the selected field maps to its `c_<field id>` column. The plugin reads the Geolocation JSON values and displays valid `latitude` and `longitude` pairs. Marker popups show the saved address and detail when present.

This dashboard displays all valid location rows in the selected form table to users who can access the Userview menu. Configure Userview permissions accordingly. The map uses OpenStreetMap tiles and includes attribution; internet access and compliance with the OpenStreetMap tile usage policy are required.
