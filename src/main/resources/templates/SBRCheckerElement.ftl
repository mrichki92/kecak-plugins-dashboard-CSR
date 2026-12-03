<!-- Tombol Sejajar Field NIK & Area Banner Peringatan -->
<div class="form-cell" ${elementMetaData!}>
  <div id="wrapBtnCekSbr_${element.properties.id!}" style="margin: 6px 0 12px 0;">
    <button type="button" id="btnCekSbrInstan_${element.properties.id!}" style="background:#0284c7;color:#fff;border:none;padding:8px 16px;border-radius:4px;cursor:pointer;font-weight:600;">
      Cek SBR Instan
    </button>
  </div>
  <div id="bannerSbr_${element.properties.id!}" style="display:none;margin:10px 0 14px 0;padding:12px 16px;border-radius:6px;font-size:13px;line-height:1.5;"></div>
</div>

<script>
  $(document).ready(function() {
    var elemId = "${element.properties.id!}";
    var nikFieldId = "${nikFieldId!'nik_pemohon'}";
    var datalistId = "${datalistId!'dl_mst_sbr'}";
    var $wrapBtn = $('#wrapBtnCekSbr_' + elemId);
    var $banner = $('#bannerSbr_' + elemId);
    var $btn = $('#btnCekSbrInstan_' + elemId);

    // Sembunyikan tombol Cek SBR Instan jika form dimuat sebagai Subform (di halaman Scoring / Approval)
    var isSubform = $wrapBtn.closest('.subform-container, .subform-section, [id^="subform_"]').length > 0 
                    || window.location.href.indexOf('frm_proposal_scoring') !== -1 
                    || window.location.href.indexOf('_mode=assignment') !== -1;

    if (isSubform) {
      $wrapBtn.hide();
      $banner.hide();
      return;
    }

    // 0. Sejajarkan tombol otomatis dengan posisi vertikal dropdown nik_pemohon
    function sejajarkanTombolSbr() {
      var $nikField = $('[name="' + nikFieldId + '"]');
      if ($nikField.length && $wrapBtn.length && $(window).width() > 768) {
        $wrapBtn.css('margin-top', '0px');
        var selisihTop = $nikField.offset().top - $wrapBtn.offset().top;
        if (selisihTop > 0) {
          $wrapBtn.css('margin-top', selisihTop + 'px');
        }
      } else {
        $wrapBtn.css('margin-top', '6px');
      }
    }
    sejajarkanTombolSbr();
    $(window).on('resize', sejajarkanTombolSbr);

    // Helper untuk mendeteksi Base Path dan App ID secara akurat
    function getSbrApiUrl() {
      var configuredAppId = "${appId!}";
      var contextPath = "${contextPath!}";
      var pathname = window.location.pathname;
      var prefixMatch = pathname.match(/^(.*?)\/web\//);
      var prefix = prefixMatch ? prefixMatch[1] : contextPath;

      var appMatch = pathname.match(/\/web\/(?:userview|console\/app)\/([^\/]+)/);
      var appId = appMatch ? appMatch[1] : configuredAppId;

      return prefix + '/web/json/data/list/' + appId + '/' + datalistId + '?rows=1000';
    }

    // Status validasi untuk mencegah submit jika terdeteksi Gugur SBR / Duplikasi
    var isSbrBlocked = false;
    var lastBlockMessage = '';

    // 1. Panggil JSON API dl_mst_sbr via fetch() saat tombol "Cek SBR Instan" diklik
    async function cekSbrInstan() {
      var nik = $('[name="' + nikFieldId + '"]').val();

      if (!nik) {
        isSbrBlocked = false;
        $banner
          .css({ 'background': '#fef3c7', 'border': '1px solid #f59e0b', 'color': '#92400e' })
          .html('⚠️ <strong>Perhatian:</strong> Silakan pilih NIK / NIB pemohon terlebih dahulu sebelum melakukan pengecekan SBR.')
          .fadeIn(150);
        return;
      }

      var apiUrl = getSbrApiUrl();
      $btn.prop('disabled', true).text('⏳ Mengecek SBR...');

      try {
        var response = await fetch(apiUrl, { credentials: 'same-origin' });
        if (!response.ok) throw new Error('HTTP ' + response.status + ' pada URL: ' + apiUrl);
        var json = await response.json();
        var rows = (json && json.data) ? json.data : [];

        // Cari data di dl_mst_sbr yang cocok dengan NIK yang dipilih
        var row = rows.find(function(item) {
          return String(item.nik_nib || '').trim() === String(nik).trim();
        });

        if (!row) {
          isSbrBlocked = false;
          $banner
            .css({ 'background': '#fef3c7', 'border': '1px solid #f59e0b', 'color': '#92400e' })
            .html('⚠️ <strong>Data Tidak Ditemukan:</strong> NIK/NIB <code>' + nik + '</code> belum terdaftar di Master SBR.')
            .fadeIn(150);
          return;
        }

        // Ambil nilai dari JSON dl_mst_sbr
        var nama = row.nama_penerima || '';
        var blacklist = row.status_blacklist || 'Aktif';
        var rawBantuan = (row.jumlah_bantuan_diterima !== undefined && row.jumlah_bantuan_diterima !== '') 
                          ? row.jumlah_bantuan_diterima 
                          : (row.riwayat_bantuan || '0');

        var jmlBantuan = Number(rawBantuan);
        var isPernahTerima = false;
        var riwayatLabel = 'Belum Pernah';

        if (!isNaN(jmlBantuan)) {
          if (jmlBantuan > 0) {
            isPernahTerima = true;
            riwayatLabel = 'Pernah Menerima (' + jmlBantuan + 'x)';
          } else {
            riwayatLabel = 'Belum Pernah';
          }
        } else {
          var teksLama = String(rawBantuan).trim();
          isPernahTerima = teksLama.toLowerCase().indexOf('pernah menerima') !== -1;
          riwayatLabel = teksLama || 'Belum Pernah';
        }

        // Isi otomatis field di Form 1A (frm_proposal_intake)
        $('[name="nama_pemohon"]').val(nama);
        $('[name="riwayat_bantuan_flag"]').val(riwayatLabel);
        $('[name="status_blacklist_flag"]').val(blacklist);

        // Cek kondisi Blacklist atau Pernah Menerima (> 0)
        var isBlacklist = blacklist.toLowerCase() === 'blacklist';

        if (isBlacklist || isPernahTerima) {
          isSbrBlocked = true;
          var alasan = [];
          if (isBlacklist) alasan.push('Status SBR: <strong>BLACKLIST</strong>');
          if (isPernahTerima) alasan.push('Riwayat Bantuan: <strong>' + riwayatLabel + '</strong>');

          // OTOMATIS UBAH STATUS PROSES MENJADI "Gugur SBR"
          $('[name="status_proses"]').val('Gugur SBR').trigger('change');

          lastBlockMessage = 'Pemohon ' + nama + ' (' + nik + ') terdeteksi Gugur / Duplikasi SBR.';

          // BANNER MERAH PERINGATAN
          $banner
            .css({ 'background': '#fee2e2', 'border': '1px solid #ef4444', 'color': '#991b1b' })
            .html(
              '⛔ <strong>PERINGATAN GUGUR / DUPLIKASI SBR!</strong><br>' +
              'Pemohon <strong>' + nama + '</strong> (' + nik + ') terdeteksi bermasalah:<br>• ' +
              alasan.join('<br>• ') +
              '<br><em>Status Proses otomatis diubah menjadi <strong>Gugur SBR</strong>.</em>'
            )
            .fadeIn(150);
        } else {
          isSbrBlocked = false;
          lastBlockMessage = '';

          // PASTIKAN STATUS PROSES TETAP "Submitted" JIKA BERSIH
          $('[name="status_proses"]').val('Submitted').trigger('change');

          // BANNER HIJAU BERSIH
          $banner
            .css({ 'background': '#dcfce7', 'border': '1px solid #22c55e', 'color': '#166534' })
            .html(
              '✅ <strong>LOLOS VERIFIKASI SBR (BERSIH)</strong><br>' +
              'Pemohon <strong>' + nama + '</strong> (' + nik + ') berstatus <strong>' + blacklist + '</strong> dengan riwayat bantuan: <strong>' + riwayatLabel + '</strong>.'
            )
            .fadeIn(150);
        }
      } catch (err) {
        $banner
          .css({ 'background': '#fee2e2', 'border': '1px solid #ef4444', 'color': '#991b1b' })
          .html('❌ <strong>Gagal memanggil API SBR:</strong> ' + err.message)
          .fadeIn(150);
      } finally {
        $btn.prop('disabled', false).text('Cek SBR Instan');
      }
    }

    $btn.on('click', cekSbrInstan);

    // Otomatis jalankan cek saat dropdown nik_pemohon berubah
    $(document).on('change', '[name="' + nikFieldId + '"]', function() {
      cekSbrInstan();
    });

    // Cegat submit form jika terdeteksi Gugur SBR / Duplikasi
    $wrapBtn.closest('form').on('submit', function(e) {
      if (isSbrBlocked) {
        e.preventDefault();
        e.stopImmediatePropagation();
        $banner.fadeIn(150);
        $('html, body').animate({ scrollTop: $banner.offset().top - 100 }, 300);
        return false;
      }
    });

    // 2. Blokir huruf/simbol real-time pada Nominal Pengajuan (tetap izinkan angka & titik ribuan)
    $('[name="nominal_pengajuan"]').on('input', function() {
      var cleanVal = $(this).val().replace(/[^0-9.]/g, '');
      $(this).val(cleanVal);
    });
  });
</script>