<link rel="stylesheet" href="${request.contextPath}/plugin/${className}/node_modules/leaflet/dist/leaflet.css?v=${assetVersion}">
<style>
    /* === STYLE 4 KARTU KPI SCORECARD === */
    .kpi-scorecard-grid,
    .kpi-scorecard-grid * {
        box-sizing: border-box !important;
    }
    .kpi-scorecard-grid {
        display: grid !important;
        grid-template-columns: repeat(auto-fit, minmax(220px, 1fr)) !important;
        gap: 16px !important;
        width: 100% !important;
        margin-bottom: 20px !important;
    }
    .kpi-card {
        background: #ffffff !important;
        border: 1px solid #e2e8f0 !important;
        border-radius: 8px !important;
        padding: 16px 18px !important;
        box-shadow: 0 1px 3px rgba(0,0,0,0.06) !important;
        display: flex !important;
        flex-direction: column !important;
        justify-content: space-between !important;
        border-left-width: 4px !important;
    }
    .kpi-card-blue { border-left-color: #0284c7 !important; }
    .kpi-card-green { border-left-color: #16a34a !important; }
    .kpi-card-amber { border-left-color: #d97706 !important; }
    .kpi-card-red { border-left-color: #dc2626 !important; }

    .kpi-label {
        font-size: 12px !important;
        font-weight: 700 !important;
        text-transform: uppercase !important;
        letter-spacing: 0.4px !important;
        color: #64748b !important;
        margin-bottom: 8px !important;
    }
    .kpi-value {
        font-size: 24px !important;
        font-weight: 800 !important;
        color: #0f172a !important;
        line-height: 1.2 !important;
        margin-bottom: 6px !important;
    }
    .kpi-sub {
        font-size: 12px !important;
        color: #475569 !important;
    }

    /* === STYLE PETA & SBR CHECKER === */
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
    .csr-audit-datalist {
        margin-top: 20px !important;
    }
    .csr-audit-datalist,
    .csr-audit-datalist * {
        box-sizing: border-box !important;
    }
    .csr-audit-datalist-table-wrap {
        overflow-x: auto !important;
    }
    .csr-audit-datalist-status {
        color: inherit !important;
        font-size: 13px !important;
        margin: 0 0 10px 0 !important;
    }
    .csr-audit-datalist nav {
        display: flex !important;
        justify-content: flex-end !important;
        margin-top: 14px !important;
    }
    .csr-audit-datalist-pagination {
        display: flex !important;
        flex-wrap: wrap !important;
        justify-content: flex-end !important;
        gap: 6px !important;
        list-style: none !important;
        margin: 0 !important;
        padding: 0 !important;
    }
    .csr-audit-datalist-pagination li {
        list-style: none !important;
        margin: 0 !important;
        padding: 0 !important;
    }
    .csr-audit-datalist-page-button {
        min-width: 36px !important;
        padding: 7px 11px !important;
        border: 1px solid rgba(127, 127, 127, 0.35) !important;
        border-radius: 6px !important;
        background: transparent !important;
        color: inherit !important;
        font: inherit !important;
        font-size: 13px !important;
        line-height: 1.3 !important;
        cursor: pointer !important;
    }
    .csr-audit-datalist-page-button:hover:not(:disabled) {
        background: rgba(127, 127, 127, 0.09) !important;
    }
    .csr-audit-datalist-page-button.is-active {
        border-color: currentColor !important;
        font-weight: 700 !important;
        text-decoration: underline !important;
    }
    .csr-audit-datalist-page-button:focus-visible {
        outline: 2px solid currentColor !important;
        outline-offset: 2px !important;
    }
    .csr-audit-datalist-page-button:disabled {
        cursor: not-allowed !important;
        opacity: 0.5 !important;
    }
</style>

<!-- BAGIAN ATAS: 4 KARTU EXECUTIVE KPI SCORECARD -->
<div id="plg_kpi_scorecard" class="kpi-scorecard-grid">
    <div class="kpi-card kpi-card-blue">
        <div class="kpi-label">Total Proposal Approved</div>
        <div class="kpi-value" id="kpi_val_proposal">...</div>
        <div class="kpi-sub" id="kpi_sub_proposal">Memuat dari dl_proposal_masuk</div>
    </div>

    <div class="kpi-card kpi-card-green">
        <div class="kpi-label">Rata-rata SROI Flagship</div>
        <div class="kpi-value" id="kpi_val_sroi">...</div>
        <div class="kpi-sub" id="kpi_sub_sroi">Memuat dari dl_flagship_kinerja</div>
    </div>

    <div class="kpi-card kpi-card-amber">
        <div class="kpi-label">Total Portofolio PUMK</div>
        <div class="kpi-value" id="kpi_val_portofolio">...</div>
        <div class="kpi-sub" id="kpi_sub_portofolio">Memuat dari dl_pumk_portofolio</div>
    </div>

    <div class="kpi-card kpi-card-red">
        <div class="kpi-label">Jumlah NPL PUMK</div>
        <div class="kpi-value" id="kpi_val_npl">...</div>
        <div class="kpi-sub" id="kpi_sub_npl">Monitoring lapangan: <span id="kpi_sub_lapangan">...</span></div>
    </div>
</div>

<!-- BAGIAN BAWAH: PETA SEBARAN CSR & SBR CHECKER -->
<div class="csr-dashboard-grid">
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

            <div id="dash_sbr_banner" style="display: none; padding: 12px; border-radius: 6px; font-size: 13px; line-height: 1.5; margin-top: 4px; word-break: break-word;"></div>
        </div>
    </div>
</div>

<div class="csr-card csr-audit-datalist">
    <h3 class="csr-card-title">Audit Trail</h3>
    <#if !auditDatalistId?has_content>
        <p class="csr-audit-datalist-status">Pilih datalist pada pengaturan Dashboard CSR untuk menampilkan tabel.</p>
    <#elseif auditDatalistError??>
        <div class="alert alert-warning">${auditDatalistError?html}</div>
    <#else>
        <section class="csr-audit-datalist-content"
                 data-datalist-id="${auditDatalistId?html}"
                 data-app-id="${(appId!'')?html}"
                 data-app-version="${(appVersion!'1')?html}">
            <p class="csr-audit-datalist-status" aria-live="polite">Memuat data...</p>
            <div class="csr-audit-datalist-table-wrap">
                <table class="table table-striped table-bordered table-hover csr-audit-datalist-table">
                    <thead>
                        <tr>
                            <#list auditDatalistColumns as column>
                                <th data-column="${column.name?html}">${column.label?html}</th>
                            </#list>
                        </tr>
                    </thead>
                    <tbody></tbody>
                </table>
            </div>
            <nav aria-label="Pagination audit trail">
                <ul class="pagination csr-audit-datalist-pagination"></ul>
            </nav>
        </section>
    </#if>
</div>

<#if !errorMessage??>
    <script src="${request.contextPath}/plugin/${className}/node_modules/leaflet/dist/leaflet.js?v=${assetVersion}"></script>
    <script src="${request.contextPath}/plugin/${className}/csr-dashboard.js?v=${assetVersion}"></script>
</#if>

<!-- SCRIPT 1: LOAD 4 KPI SCORECARD -->
<script>
(function() {
    const baseAppApi = "${request.contextPath}/web/json/data/app/${appId!}/1/datalist";

    async function fetchDatalistRows(datalistId) {
        const res = await fetch(baseAppApi + "/" + encodeURIComponent(datalistId) + "?rows=1000", {
            method: "GET",
            credentials: "same-origin",
            headers: { "Accept": "application/json" }
        });
        if (!res.ok) throw new Error("HTTP " + res.status);
        const json = await res.json();
        return json.data || [];
    }

    function parseNumber(val) {
        if (val === null || val === undefined) return 0;
        const parts = String(val).replace(/[^0-9.,-]/g, "").split(".");
        if (parts.length > 2) return parseFloat(parts.join("")) || 0;
        return parseFloat(String(val).replace(/[^0-9.,-]/g, "").replace(/,/g, ".")) || 0;
    }

    function formatRupiahRingkas(angka) {
        if (angka >= 1000000000) return "Rp " + (angka / 1000000000).toFixed(2).replace(".", ",") + " M";
        if (angka >= 1000000) return "Rp " + (angka / 1000000).toFixed(1).replace(".", ",") + " Jt";
        return "Rp " + Math.round(angka).toLocaleString("id-ID");
    }

    function pickField(row, candidates) {
        for (const key of candidates) {
            if (row[key] !== undefined && row[key] !== null && String(row[key]).trim() !== "") return row[key];
        }
        const rowKeys = Object.keys(row);
        for (const cand of candidates) {
            const foundKey = rowKeys.find(k => k.toLowerCase().includes(cand.toLowerCase()));
            if (foundKey && row[foundKey] !== undefined && String(row[foundKey]).trim() !== "") return row[foundKey];
        }
        return "";
    }

    async function loadAllKpis() {
        const [resProposal, resFlagship, resPumk, resLaporan] = await Promise.allSettled([
            fetchDatalistRows("dl_proposal_masuk"),
            fetchDatalistRows("dl_flagship_kinerja"),
            fetchDatalistRows("dl_pumk_portofolio"),
            fetchDatalistRows("dl_laporan_lapangan")
        ]);

        if (resProposal.status === "fulfilled") {
            const rows = resProposal.value;
            const approvedRows = rows.filter(r => {
                const st = String(pickField(r, ["status_proses", "status", "status_approval", "keputusan"])).toLowerCase();
                return st.includes("approve") || st.includes("setuju") || st.includes("disetujui");
            });
            document.getElementById("kpi_val_proposal").innerText = approvedRows.length + " Proposal";
            document.getElementById("kpi_sub_proposal").innerText = "Dari total " + rows.length + " proposal masuk";
        } else {
            document.getElementById("kpi_val_proposal").innerText = "0 Proposal";
            document.getElementById("kpi_sub_proposal").innerText = "API dl_proposal_masuk (" + resProposal.reason.message + ")";
        }

        if (resFlagship.status === "fulfilled") {
            const rows = resFlagship.value;
            const sroiValues = rows.map(r => parseNumber(pickField(r, ["rasio_sroi", "sroi", "nilai_sroi", "skor_sroi"]))).filter(v => v > 0);
            const avgSroi = sroiValues.length > 0 ? (sroiValues.reduce((a, b) => a + b, 0) / sroiValues.length) : 0;
            document.getElementById("kpi_val_sroi").innerText = avgSroi.toFixed(2) + "x";
            document.getElementById("kpi_sub_sroi").innerText = sroiValues.length + " program Flagship terukur";
        } else {
            document.getElementById("kpi_val_sroi").innerText = "0,00x";
            document.getElementById("kpi_sub_sroi").innerText = "API dl_flagship_kinerja (" + resFlagship.reason.message + ")";
        }

        if (resPumk.status === "fulfilled") {
            const rows = resPumk.value;
            let totalNominal = 0;
            let nplCount = 0;
            rows.forEach(r => {
                totalNominal += parseNumber(pickField(r, ["nominal_pinjaman", "plafon", "nilai_pinjaman", "jumlah_pinjaman", "nominal", "saldo_pokok"]));
                const kol = String(pickField(r, ["status_kolektibilitas", "kolektibilitas", "status_pinjaman", "status_npl", "status"])).toLowerCase();
                if (kol.includes("npl") || kol.includes("macet") || kol.includes("diragukan") || kol.includes("kurang lancar") || kol.includes("kol 3") || kol.includes("kol 4") || kol.includes("kol 5")) {
                    nplCount++;
                }
            });
            document.getElementById("kpi_val_portofolio").innerText = formatRupiahRingkas(totalNominal);
            document.getElementById("kpi_sub_portofolio").innerText = rows.length + " mitra binaan PUMK aktif";

            document.getElementById("kpi_val_npl").innerText = nplCount + " Mitra";
            const nplPct = rows.length > 0 ? ((nplCount / rows.length) * 100).toFixed(1) : "0.0";
            document.getElementById("kpi_sub_npl").innerHTML = "Rasio NPL: <b>" + nplPct + "%</b> | Survei: <span id='kpi_sub_lapangan'>...</span>";
        } else {
            document.getElementById("kpi_val_portofolio").innerText = "Rp 0";
            document.getElementById("kpi_sub_portofolio").innerText = "API dl_pumk_portofolio (" + resPumk.reason.message + ")";
            document.getElementById("kpi_val_npl").innerText = "0 Mitra";
        }

        const elLapangan = document.getElementById("kpi_sub_lapangan");
        if (elLapangan) {
            elLapangan.innerText = resLaporan.status === "fulfilled" ? (resLaporan.value.length + " laporan") : "0 laporan";
        }
    }

    loadAllKpis();
})();
</script>

<!-- SCRIPT 2: SBR INSTANT NIK CHECKER -->
<script>
(function() {
    const btn = document.getElementById("dash_btn_cek_sbr");
    const input = document.getElementById("dash_nik_input");
    const banner = document.getElementById("dash_sbr_banner");

    function getSbrApiUrls() {
        const pathname = window.location.pathname;
        const prefixMatch = pathname.match(/^(.*?)\/web\//);
        const prefix = prefixMatch ? prefixMatch[1] : "${request.contextPath}";
        const appMatch = pathname.match(/\/web\/(?:userview|console\/app)\/([^\/]+)/);
        const appId = appMatch ? appMatch[1] : "${appId!}";
        return [
            prefix + "/web/json/data/list/" + appId + "/dl_mst_sbr?rows=1000",
            prefix + "/web/json/data/app/" + appId + "/1/datalist/dl_mst_sbr?rows=1000"
        ];
    }

    function stripHtml(val) {
        if (val === null || val === undefined) return "";
        return String(val).replace(/<[^>]*>/g, "").trim();
    }

    btn.addEventListener("click", async function() {
        const nik = input.value.trim();
        if (!nik) {
            showBanner("yellow", "⚠️ <strong>Perhatian:</strong> Silakan masukkan NIK / NIB pemohon terlebih dahulu sebelum melakukan pengecekan SBR.");
            return;
        }

        btn.disabled = true;
        btn.innerText = "⏳ Mengecek SBR...";

        try {
            let rows = null;
            let lastErr = "";
            for (const url of getSbrApiUrls()) {
                const response = await fetch(url, { credentials: "same-origin" });
                if (response.ok) {
                    const json = await response.json();
                    if (json && Array.isArray(json.data)) {
                        rows = json.data;
                        break;
                    }
                } else {
                    lastErr = "HTTP " + response.status + " pada " + url;
                }
            }

            if (!rows) {
                throw new Error(lastErr || "Gagal mengambil data dl_mst_sbr");
            }

            const row = rows.find(function(item) {
                return stripHtml(item.nik_nib) === nik;
            });

            if (!row) {
                showBanner("yellow", "⚠️ <strong>Data Tidak Ditemukan:</strong> NIK/NIB <code>" + nik + "</code> belum terdaftar di Master SBR.");
                return;
            }

            const nama = stripHtml(row.nama_penerima);
            const blacklist = stripHtml(row.status_blacklist) || "Aktif";
            const rawBantuan = (row.jumlah_bantuan_diterima !== undefined && stripHtml(row.jumlah_bantuan_diterima) !== "")
                ? stripHtml(row.jumlah_bantuan_diterima)
                : (stripHtml(row.riwayat_bantuan) || "0");

            const jmlBantuan = Number(rawBantuan);
            let isPernahTerima = false;
            let riwayatLabel = "Belum Pernah";

            if (!isNaN(jmlBantuan)) {
                if (jmlBantuan > 0) {
                    isPernahTerima = true;
                    riwayatLabel = "Pernah Menerima (" + jmlBantuan + "x)";
                } else {
                    riwayatLabel = "Belum Pernah";
                }
            } else {
                const teksLama = String(rawBantuan).trim();
                isPernahTerima = teksLama.toLowerCase().indexOf("pernah menerima") !== -1;
                riwayatLabel = teksLama || "Belum Pernah";
            }

            const isBlacklist = blacklist.toLowerCase() === "blacklist";

            if (isBlacklist || isPernahTerima) {
                const alasan = [];
                if (isBlacklist) alasan.push("Status SBR: <strong>BLACKLIST</strong>");
                if (isPernahTerima) alasan.push("Riwayat Bantuan: <strong>" + riwayatLabel + "</strong>");

                showBanner(
                    "red",
                    "⛔ <strong>PERINGATAN GUGUR / DUPLIKASI SBR!</strong><br>" +
                    "Pemohon <strong>" + nama + "</strong> (" + nik + ") terdeteksi bermasalah:<br>• " +
                    alasan.join("<br>• ")
                );
            } else {
                showBanner(
                    "green",
                    "✅ <strong>LOLOS VERIFIKASI SBR (BERSIH)</strong><br>" +
                    "Pemohon <strong>" + nama + "</strong> (" + nik + ") berstatus <strong>" + blacklist + "</strong> dengan riwayat bantuan: <strong>" + riwayatLabel + "</strong>."
                );
            }
        } catch (err) {
            showBanner("red", "❌ <strong>Gagal memanggil API SBR:</strong> " + err.message);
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
            banner.style.border = "1px solid #ef4444";
        } else if (type === "yellow") {
            banner.style.backgroundColor = "#fef3c7";
            banner.style.color = "#92400e";
            banner.style.border = "1px solid #f59e0b";
        } else {
            banner.style.backgroundColor = "#dcfce7";
            banner.style.color = "#166534";
            banner.style.border = "1px solid #22c55e";
        }
    }
})();
</script>

<script>
(function() {
    const root = document.querySelector(".csr-audit-datalist-content");
    if (!root) return;

    const pageSize = 10;
    const status = root.querySelector(".csr-audit-datalist-status");
    const body = root.querySelector("tbody");
    const columns = Array.from(root.querySelectorAll("thead th")).map(function(header) {
        return header.dataset.column;
    });
    const pagination = root.querySelector(".csr-audit-datalist-pagination");
    let page = 0;
    let loading = false;

    function renderRows(rows) {
        body.textContent = "";
        rows.forEach(function(row) {
            const tr = document.createElement("tr");
            columns.forEach(function(column) {
                const td = document.createElement("td");
                const value = row[column];
                td.textContent = value === null || value === undefined ? "" : String(value);
                tr.appendChild(td);
            });
            body.appendChild(tr);
        });
    }

    async function loadRows() {
        if (loading) return;
        loading = true;
        pagination.textContent = "";
        status.textContent = "Memuat data...";
        try {
            const url = "${request.contextPath}/web/json/data/app/"
                + encodeURIComponent(root.dataset.appId) + "/"
                + encodeURIComponent(root.dataset.appVersion) + "/datalist/"
                + encodeURIComponent(root.dataset.datalistId)
                + "?start=" + (page * pageSize) + "&rows=" + (pageSize + 1);
            const response = await fetch(url, {
                method: "GET",
                credentials: "same-origin",
                headers: { "Accept": "application/json" }
            });
            if (!response.ok) throw new Error("HTTP " + response.status);
            const result = await response.json();
            if (!result || !Array.isArray(result.data)) {
                throw new Error("Format data datalist tidak valid.");
            }
            const rows = result.data.slice(0, pageSize);
            const total = Number(result.total);
            const hasTotal = Number.isFinite(total) && total >= 0;
            const hasNext = hasTotal
                ? (page + 1) * pageSize < total
                : result.data.length > pageSize;
            const pageCount = hasTotal
                ? Math.ceil(total / pageSize)
                : page + 1 + (hasNext ? 1 : 0);

            renderRows(rows);
            status.textContent = rows.length
                ? "Menampilkan " + (page * pageSize + 1) + "-" + (page * pageSize + rows.length)
                    + (hasTotal ? " dari " + total : "") + " baris."
                : "Tidak ada data pada halaman ini.";
            renderPagination(pageCount, hasNext);
        } catch (error) {
            body.textContent = "";
            status.textContent = "Gagal memuat datalist: " + error.message;
        } finally {
            loading = false;
        }
    }

    function renderPagination(pageCount, hasNext) {
        pagination.textContent = "";
        const firstPage = Math.max(0, page - 2);
        const lastPage = Math.min(pageCount - 1, page + 2);
        addPageControl("‹", page - 1, page === 0, false, "Sebelumnya");
        for (let pageNumber = firstPage; pageNumber <= lastPage; pageNumber++) {
            addPageControl(String(pageNumber + 1), pageNumber, false, pageNumber === page);
        }
        addPageControl("›", page + 1, !hasNext, false, "Berikutnya");
    }

    function addPageControl(label, targetPage, disabled, active, ariaLabel) {
        const item = document.createElement("li");
        if (disabled) item.classList.add("disabled");
        if (active) item.classList.add("active");

        const button = document.createElement("button");
        button.type = "button";
        button.className = "csr-audit-datalist-page-button";
        button.textContent = label;
        button.disabled = disabled;
        button.setAttribute("aria-label", ariaLabel || "Halaman " + label);
        if (ariaLabel) button.title = ariaLabel;
        if (active) {
            button.classList.add("is-active");
            button.setAttribute("aria-current", "page");
        }
        button.addEventListener("click", function() {
            if (!disabled && !active && targetPage >= 0) {
                page = targetPage;
                loadRows();
            }
        });

        item.appendChild(button);
        pagination.appendChild(item);
    }

    loadRows();
})();
</script>
