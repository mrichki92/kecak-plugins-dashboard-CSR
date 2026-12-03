<div class="form-cell" ${elementMetaData!}>
    <label class="label">${element.properties.label!'Validasi SBR'}</label>
    
    <div style="display: flex; flex-direction: column; gap: 10px; max-width: 500px;">
        <div>
            <button type="button" id="btn_cek_sbr_${element.properties.id!}" 
                    style="background-color: #0284c7; color: white; border: none; padding: 8px 16px; border-radius: 6px; cursor: pointer; font-weight: 600;">
                🔍 Cek SBR
            </button>
        </div>

        <!-- Area Banner Hasil -->
        <div id="sbr_banner_${element.properties.id!}" style="display: none; padding: 12px 16px; border-radius: 6px; font-size: 14px; line-height: 1.5; word-break: break-word;"></div>
    </div>
</div>

<script>
(function() {
    const btn = document.getElementById("btn_cek_sbr_${element.properties.id!}");
    const banner = document.getElementById("sbr_banner_${element.properties.id!}");
    const nikFieldSelector = "[name='${nikFieldId!}']";
    // Endpoint JSON API Datalist di Kecak menggunakan /datalist/
    const apiUrl = "${contextPath!}/web/json/data/app/${appId!}/1/datalist/${datalistId!}";

    btn.addEventListener("click", async function() {
        const nikInput = document.querySelector(nikFieldSelector);
        const nik_nib = nikInput ? nikInput.value.trim() : "";

        if (!nik_nib) {
            showBanner("red", "⚠️ Harap pilih atau isi nomor NIK / NIB terlebih dahulu sebelum melakukan pengecekan.");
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
                    showBanner("red", "🚫 <strong>PERINGATAN BLACKLIST:</strong> NIK/NIB <b>" + nik_nib + "</b>" + nama_penerima + " terdaftar dalam daftar Blacklist SBR.");
                } else if (years_receive.includes("2026")) {
                    showBanner("red", "⚠️ <strong>PERNAH MENERIMA (2026):</strong> NIK/NIB <b>" + nik_nib + "</b>" + nama_penerima + " berstatus Pernah Menerima bantuan pada tahun 2026.");
                } else {
                    showBanner("green", "✅ <strong>BERSIH:</strong> NIK/NIB <b>" + nik_nib + "</b>" + nama_penerima + " memenuhi syarat dan tidak bermasalah di database SBR.");
                }
            } else {
                showBanner("green", "✅ <strong>BERSIH:</strong> NIK/NIB <b>" + nik_nib + "</b> tidak ditemukan dalam daftar Blacklist maupun penerima 2026.");
            }
        } catch (err) {
            console.error("SBR Checker Error:", err);
            showBanner("red", "❌ Error koneksi API: " + err.message);
        } finally {
            btn.disabled = false;
            btn.innerText = "🔍 Cek SBR";
        }
    });

    function showBanner(type, htmlMessage) {
        banner.style.display = "block";
        banner.innerHTML = htmlMessage;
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