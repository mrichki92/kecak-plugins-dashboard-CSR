<link rel="stylesheet" href="${request.contextPath}/plugin/${className}/node_modules/leaflet/dist/leaflet.css?v=${assetVersion}">
<style>
    .csr-dashboard-grid,
    .csr-dashboard-grid * {
        box-sizing: border-box !important;
    }
    .csr-dashboard-grid {
        display: flex !important;
        flex-wrap: wrap !important;
        gap: 20px !important;
        align-items: stretch !important;
        width: 100% !important;
        margin-top: 10px !important;
    }
    .csr-card-map {
        flex: 2 1 550px !important;
        min-width: 0 !important;
    }
    .csr-card-sbr {
        flex: 1 1 320px !important;
        min-width: 0 !important;
    }
    .csr-card {
        background: #ffffff !important;
        border: 1px solid #e2e8f0 !important;
        border-radius: 8px !important;
        padding: 16px !important;
        box-shadow: 0 1px 3px rgba(0,0,0,0.08) !important;
    }
    .csr-card-title {
        margin: 0 0 12px 0 !important;
        font-size: 16px !important;
        font-weight: 700 !important;
        color: #1e293b !important;
        border-bottom: 1px solid #f1f5f9 !important;
        padding-bottom: 8px !important;
    }
    .csr-dashboard-map {
        width: 100% !important;
        height: 500px !important;
        min-height: 320px !important;
        border: 1px solid #bbb !important;
        border-radius: 4px !important;
        z-index: 1 !important;
    }
    .csr-dashboard-map-status {
        margin: 0 0 8px 0 !important;
        font-size: 13px !important;
        color: #475569 !important;
    }
    .csr-dashboard-map-points {
        display: none !important;
    }
</style>

<div class="csr-dashboard-grid">
    <!-- CARD 1: PETA SEBARAN CSR -->
    <div class="csr-card csr-card-map">
        <h3 class="csr-card-title">Sebaran Lokasi CSR</h3>
        <#if errorMessage??>
            <div class="alert alert-warning">${errorMessage?html}</div>
        <#else>
            <section class="csr-dashboard" data-location-count="${locationCount!0}">
                <p class="csr-dashboard-map-status" aria-live="polite">${locationCount!0} lokasi ditampilkan.</p>
                <div class="csr-dashboard-map" role="application" aria-label="Peta sebaran lokasi CSR"></div>
                <div class="csr-dashboard-map-points">
                    <#list locations![] as location>
                        <div class="csr-dashboard-map-point"
                             data-latitude="${location.latitude?html}"
                             data-longitude="${location.longitude?html}"
                             data-address="${location.address?html}"
                             data-detail="${location.detail?html}"></div>
                    </#list>
                </div>
            </section>
        </#if>
    </div>

    <!-- CARD 2: SBR INSTANT NIK CHECKER -->
    <div class="csr-card csr-card-sbr">
        <h3 class="csr-card-title">SBR Instant NIK Checker</h3>
        <div style="display: flex; flex-direction: column; gap: 10px;">
            <label for="dash_nik_input" style="font-size: 13px; font-weight: 600; color: #334155;">Nomor Induk Kependudukan (NIK / NIB)</label>
            <input type="text" id="dash_nik_input" placeholder="Masukkan 16 digit NIK / NIB..." maxlength="16"
                   style="width: 100%; padding: 8px 12px; border: 1px solid #cbd5e1; border-radius: 6px; font-size: 14px;">
            
            <button type="button" id="dash_btn_cek_sbr"
                    style="background-color: #0284c7; color: white; border: none; padding: 9px 16px; border-radius: 6px; cursor: pointer; font-weight: 600; width: 100%;">
                🔍 Cek SBR
            </button>

            <!-- Area Banner Merah / Hijau -->
            <div id="dash_sbr_banner" style="display: none; padding: 12px; border-radius: 6px; font-size: 13px; line-height: 1.5; margin-top: 4px; word-break: break-word;"></div>
        </div>
    </div>
</div>

<#if !errorMessage??>
    <script src="${request.contextPath}/plugin/${className}/node_modules/leaflet/dist/leaflet.js?v=${assetVersion}"></script>
    <script src="${request.contextPath}/plugin/${className}/csr-dashboard.js?v=${assetVersion}"></script>
</#if>

<script>
(function() {
    const btn = document.getElementById("dash_btn_cek_sbr");
    const input = document.getElementById("dash_nik_input");
    const banner = document.getElementById("dash_sbr_banner");
    // Endpoint JSON API Datalist di Kecak menggunakan /datalist/
    const apiUrl = "${request.contextPath}/web/json/data/app/${appId!}/1/datalist/dl_mst_sbr";

    btn.addEventListener("click", async function() {
        const nik_nib = input.value.trim();
        if (!nik_nib) {
            showBanner("red", "⚠️ Harap masukkan nomor NIK / NIB terlebih dahulu.");
            return;
        }

        btn.disabled = true;
        btn.innerText = "Memeriksa...";

        try {
            const response = await fetch(apiUrl + "?nik_nib=" + encodeURIComponent(nik_nib), {
                method: "GET",
                credentials: "same-origin",
                headers: {
                    "Accept": "application/json"
                }
            });

            if (!response.ok) {
                throw new Error("HTTP " + response.status + " (" + response.statusText + ") pada " + apiUrl);
            }

            const result = await response.json();
            const rows = result.data || [];

            // Cocokkan dengan kolom asli datalist: nik_nib
            const matched = rows.find(row => String(row.nik_nib || "").trim() === nik_nib);

            if (matched) {
                const status_blacklist = String(matched.status_blacklist || "").toLowerCase();
                const years_receive = String(matched.years_receive || "");
                const nama_penerima = matched.nama_penerima ? " (" + matched.nama_penerima + ")" : "";

                if (status_blacklist.includes("blacklist") || status_blacklist === "ya" || status_blacklist === "yes" || status_blacklist === "true" || status_blacklist === "1") {
                    showBanner("red", "🚫 <strong>BLACKLIST:</strong> NIK/NIB <b>" + nik_nib + "</b>" + nama_penerima + " masuk dalam daftar Blacklist SBR.");
                } else if (years_receive.includes("2026")) {
                    showBanner("red", "⚠️ <strong>PERNAH MENERIMA (2026):</strong> NIK/NIB <b>" + nik_nib + "</b>" + nama_penerima + " sudah tercatat menerima bantuan di tahun 2026.");
                } else {
                    showBanner("green", "✅ <strong>BERSIH:</strong> NIK/NIB <b>" + nik_nib + "</b>" + nama_penerima + " lolos pengecekan SBR.");
                }
            } else {
                showBanner("green", "✅ <strong>BERSIH:</strong> NIK/NIB <b>" + nik_nib + "</b> tidak terdaftar di Blacklist maupun penerima 2026.");
            }
        } catch (err) {
            console.error("SBR Checker Error:", err);
            showBanner("red", "❌ Error koneksi API: " + err.message);
        } finally {
            btn.disabled = false;
            btn.innerText = "🔍 Cek SBR";
        }
    });

    function showBanner(type, msg) {
        banner.style.display = "block";
        banner.innerHTML = msg;
        if (type === "red") {
            banner.style.backgroundColor = "#fee2e2";
            banner.style.color = "#991b1b";
            banner.style.border = "1px solid #f87171";
        } else {
            banner.style.backgroundColor = "#dcfce7";
            banner.style.color = "#166534";
            banner.style.border = "1px solid #4ade80";
        }
    }
})();
</script>