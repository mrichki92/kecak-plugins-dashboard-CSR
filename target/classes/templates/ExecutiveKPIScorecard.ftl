<style>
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
</style>

<div id="plg_kpi_scorecard" class="kpi-scorecard-grid">
    <!-- KARTU 1: TOTAL PROPOSAL APPROVED -->
    <div class="kpi-card kpi-card-blue">
        <div class="kpi-label">Total Proposal Approved</div>
        <div class="kpi-value" id="kpi_val_proposal">...</div>
        <div class="kpi-sub" id="kpi_sub_proposal">Memuat dari dl_proposal_masuk</div>
    </div>

    <!-- KARTU 2: RATA-RATA SROI FLAGSHIP -->
    <div class="kpi-card kpi-card-green">
        <div class="kpi-label">Rata-rata SROI Flagship</div>
        <div class="kpi-value" id="kpi_val_sroi">...</div>
        <div class="kpi-sub" id="kpi_sub_sroi">Memuat dari dl_flagship_kinerja</div>
    </div>

    <!-- KARTU 3: TOTAL PORTOFOLIO PUMK -->
    <div class="kpi-card kpi-card-amber">
        <div class="kpi-label">Total Portofolio PUMK</div>
        <div class="kpi-value" id="kpi_val_portofolio">...</div>
        <div class="kpi-sub" id="kpi_sub_portofolio">Memuat dari dl_pumk_portofolio</div>
    </div>

    <!-- KARTU 4: JUMLAH NPL PUMK -->
    <div class="kpi-card kpi-card-red">
        <div class="kpi-label">Jumlah NPL PUMK</div>
        <div class="kpi-value" id="kpi_val_npl">...</div>
        <div class="kpi-sub" id="kpi_sub_npl">Monitoring lapangan: <span id="kpi_sub_lapangan">...</span></div>
    </div>
</div>

<script>
(function() {
    const baseAppApi = "${request.contextPath}/web/json/data/app/${appId!}/${appVersion!'1'}/datalist";
    const dlProposal = "${dlProposal!'dl_proposal_masuk'}";
    const dlFlagship = "${dlFlagship!'dl_flagship_kinerja'}";
    const dlPumk = "${dlPumk!'dl_pumk_portofolio'}";
    const dlLaporan = "${dlLaporan!'dl_laporan_lapangan'}";

    async function fetchDatalistRows(datalistId) {
        const url = baseAppApi + "/" + encodeURIComponent(datalistId) + "?rows=1000";
        const res = await fetch(url, {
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
        const cleaned = String(val).replace(/[^0-9.,-]/g, "").replace(/,/g, ".");
        // Jika format ribuan Indonesia seperti 15.000.000
        const parts = String(val).replace(/[^0-9.,-]/g, "").split(".");
        if (parts.length > 2) {
            return parseFloat(parts.join("")) || 0;
        }
        return parseFloat(cleaned) || 0;
    }

    function formatRupiahRingkas(angka) {
        if (angka >= 1000000000) {
            return "Rp " + (angka / 1000000000).toFixed(2).replace(".", ",") + " M";
        }
        if (angka >= 1000000) {
            return "Rp " + (angka / 1000000).toFixed(1).replace(".", ",") + " Jt";
        }
        return "Rp " + Math.round(angka).toLocaleString("id-ID");
    }

    // Helper mencari kolom pertama yang cocok dari objek baris datalist
    function pickField(row, candidates) {
        for (const key of candidates) {
            if (row[key] !== undefined && row[key] !== null && String(row[key]).trim() !== "") {
                return row[key];
            }
        }
        // Fallback: cari berdasarkan substring nama key
        const rowKeys = Object.keys(row);
        for (const cand of candidates) {
            const foundKey = rowKeys.find(k => k.toLowerCase().includes(cand.toLowerCase()));
            if (foundKey && row[foundKey] !== undefined && String(row[foundKey]).trim() !== "") {
                return row[foundKey];
            }
        }
        return "";
    }

    async function loadAllKpis() {
        const [resProposal, resFlagship, resPumk, resLaporan] = await Promise.allSettled([
            fetchDatalistRows(dlProposal),
            fetchDatalistRows(dlFlagship),
            fetchDatalistRows(dlPumk),
            fetchDatalistRows(dlLaporan)
        ]);

        // 1. KPI: Total Proposal Approved (dl_proposal_masuk)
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
            document.getElementById("kpi_sub_proposal").innerText = "API " + dlProposal + " (" + resProposal.reason.message + ")";
        }

        // 2. KPI: Rata-rata SROI Flagship (dl_flagship_kinerja)
        if (resFlagship.status === "fulfilled") {
            const rows = resFlagship.value;
            const sroiValues = rows
                .map(r => parseNumber(pickField(r, ["rasio_sroi", "sroi", "nilai_sroi", "skor_sroi"])))
                .filter(v => v > 0);
            const avgSroi = sroiValues.length > 0
                ? (sroiValues.reduce((a, b) => a + b, 0) / sroiValues.length)
                : 0;
            document.getElementById("kpi_val_sroi").innerText = avgSroi.toFixed(2) + "x";
            document.getElementById("kpi_sub_sroi").innerText = sroiValues.length + " program Flagship terukur";
        } else {
            document.getElementById("kpi_val_sroi").innerText = "0,00x";
            document.getElementById("kpi_sub_sroi").innerText = "API " + dlFlagship + " (" + resFlagship.reason.message + ")";
        }

        // 3. KPI: Total Portofolio PUMK & Jumlah NPL PUMK (dl_pumk_portofolio)
        if (resPumk.status === "fulfilled") {
            const rows = resPumk.value;
            let totalNominal = 0;
            let nplCount = 0;

            rows.forEach(r => {
                const nominal = parseNumber(pickField(r, ["nominal_pinjaman", "plafon", "nilai_pinjaman", "jumlah_pinjaman", "nominal", "saldo_pokok"]));
                totalNominal += nominal;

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
            document.getElementById("kpi_sub_portofolio").innerText = "API " + dlPumk + " (" + resPumk.reason.message + ")";
            document.getElementById("kpi_val_npl").innerText = "0 Mitra";
        }

        // 4. Data Pendukung: Monitoring Laporan Lapangan (dl_laporan_lapangan)
        const elLapangan = document.getElementById("kpi_sub_lapangan");
        if (elLapangan) {
            if (resLaporan.status === "fulfilled") {
                elLapangan.innerText = resLaporan.value.length + " laporan";
            } else {
                elLapangan.innerText = "0 laporan";
            }
        }
    }

    loadAllKpis();
})();
</script>