(function () {
    "use strict";

    function initialize(root) {
        if (root.dataset.initialized === "true") {
            return;
        }
        root.dataset.initialized = "true";

        var mapNode = root.querySelector(".csr-dashboard-map");
        var status = root.querySelector(".csr-dashboard-map-status");
        var points = Array.prototype.slice.call(
            root.querySelectorAll(".csr-dashboard-map-point")
        );
        var map = L.map(mapNode).setView([-2.5, 118], 4);

        L.tileLayer("https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png", {
            maxZoom: 19,
            attribution: '&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a> contributors'
        }).addTo(map);

        var bounds = [];
        points.forEach(function (point) {
            var latitude = Number(point.dataset.latitude);
            var longitude = Number(point.dataset.longitude);
            if (!Number.isFinite(latitude) || !Number.isFinite(longitude)) {
                return;
            }

            var marker = L.marker([latitude, longitude]).addTo(map);
            var address = point.dataset.address || "";
            var detail = point.dataset.detail || "";
            if (address || detail) {
                var popup = document.createElement("div");
                if (address) {
                    var addressLine = document.createElement("strong");
                    addressLine.textContent = address;
                    popup.appendChild(addressLine);
                }
                if (detail) {
                    var detailLine = document.createElement("div");
                    detailLine.textContent = detail;
                    popup.appendChild(detailLine);
                }
                marker.bindPopup(popup);
            }
            bounds.push([latitude, longitude]);
        });

        if (bounds.length > 0) {
            map.fitBounds(bounds, {padding: [24, 24], maxZoom: 14});
        } else {
            status.textContent = "Belum ada data koordinat valid untuk ditampilkan.";
        }

        window.setTimeout(function () {
            map.invalidateSize();
        }, 0);
    }

    function initializeAll() {
        document.querySelectorAll(".csr-dashboard").forEach(initialize);
    }

    if (document.readyState === "loading") {
        document.addEventListener("DOMContentLoaded", initializeAll);
    } else {
        initializeAll();
    }
})();
