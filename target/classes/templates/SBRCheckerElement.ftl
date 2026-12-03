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
      var $nikField = $('[name="' + nikFieldId + '"], [name$="_' + nikFieldId + '"]').first();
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

    function getSbrApiUrl(targetDatalist) {
      var pathname = window.location.pathname;
      var prefixMatch = pathname.match(/^(.*?)\/web\//);
      var prefix = prefixMatch ? prefixMatch[1] : "${contextPath!}";

      var appMatch = pathname.match(/\/web\/(?:userview|console\/app)\/([^\/]+)/);
      var appId = appMatch ? appMatch[1] : "${appId!}";

      return prefix + '/web/json/data/list/' + appId + '/' + (targetDatalist || datalistId) + '?rows=1000';
    }

    // Helper membersihkan HTML tag jika formatter datalist membungkus nilai dengan <span>/<div>
    function stripHtml(val) {
      if (val === null || val === undefined) return '';
      return String(val).replace(/<[^>]*>/g, '').trim();
    }

    var isSbrBlocked = false;

    async function cekSbrInstan() {
      var $nikField = $('[name="' + nikFieldId + '"], [name$="_' + nikFieldId + '"]').first();
      var nik = String($nikField.val() || '').trim();

      if (!nik) {
        isSbrBlocked = false;
        $banner
          .css({ 'background': '#fef3c7', 'border': '1px solid #f59e0b', 'color': '#92400e' })
          .html('⚠️ <strong>Perhatian:</strong> Silakan pilih NIK / NIB pemohon terlebih dahulu sebelum melakukan pengecekan SBR.')
          .fadeIn(150);
        return;
      }

      $btn.prop('disabled', true).text('⏳ Mengecek SBR...');

      try {
        // Ambil data dari dl_mst_sbr DAN dl_proposal_masuk secara paralel
        var [resSbr, resProposal] = await Promise.all([
          fetch(getSbrApiUrl(datalistId), { credentials: 'same-origin' }),
          fetch(getSbrApiUrl('dl_proposal_masuk'), { credentials: 'same-origin' }).catch(function() { return null; })
        ]);

        if (!resSbr.ok) throw new Error('HTTP ' + resSbr.status + ' pada ' + datalistId);
        var jsonSbr = await resSbr.json();
        var sbrRows = (jsonSbr && jsonSbr.data) ? jsonSbr.data : [];

        var matchedSbr = sbrRows.filter(function(item) {
          return stripHtml(item.nik_nib) === nik;
        });

        var proposalRows = [];
        if (resProposal && resProposal.ok) {
          var jsonProp = await resProposal.json();
          proposalRows = (jsonProp && jsonProp.data) ? jsonProp.data : [];
        }
        var existingProposals = proposalRows.filter(function(item) {
          return stripHtml(item.nik_pemohon || item.nik_nib) === nik;
        });

        if (matchedSbr.length === 0 && existingProposals.length === 0) {
          isSbrBlocked = false;
          $banner
            .css({ 'background': '#fef3c7', 'border': '1px solid #f59e0b', 'color': '#92400e' })
            .html('⚠️ <strong>Data Tidak Ditemukan:</strong> NIK/NIB <code>' + nik + '</code> belum terdaftar di Master SBR.')
            .fadeIn(150);
          return;
        }

        // Gabungkan pengecekan seluruh baris SBR yang cocok untuk NIK ini
        var nama = '';
        var blacklist = 'Aktif';
        var isBlacklist = false;
        var maxBantuan = 0;
        var teksRiwayat = '';

        matchedSbr.forEach(function(r) {
          if (!nama && r.nama_penerima) nama = stripHtml(r.nama_penerima);
          var bl = stripHtml(r.status_blacklist || 'Aktif');
          if (bl.toLowerCase() === 'blacklist') {
            isBlacklist = true;
            blacklist = bl;
          } else if (blacklist === 'Aktif' && bl) {
            blacklist = bl;
          }

          var rawBantuan = (r.jumlah_bantuan_diterima !== undefined && stripHtml(r.jumlah_bantuan_diterima) !== '')
                            ? stripHtml(r.jumlah_bantuan_diterima)
                            : stripHtml(r.riwayat_bantuan || '0');

          var angka = parseFloat(rawBantuan.replace(/[^0-9.]/g, ''));
          if (!isNaN(angka) && angka > maxBantuan) {
            maxBantuan = angka;
          }
          if (rawBantuan.toLowerCase().indexOf('pernah menerima') !== -1) {
            teksRiwayat = rawBantuan;
          }
        });

        // Hitung total riwayat bantuan (ambil nilai terbesar antara Master SBR & jumlah pengajuan yang sudah masuk)
        var totalRiwayat = Math.max(maxBantuan, existingProposals.length, matchedSbr.length > 1 ? matchedSbr.length : 0);
        var isPernahTerima = totalRiwayat > 0 || teksRiwayat !== '';
        var riwayatLabel = isPernahTerima
          ? (teksRiwayat || ('Pernah Menerima (' + totalRiwayat + 'x)'))
          : 'Belum Pernah';

        // Isi otomatis field di Form 1A (frm_proposal_intake)
        $('[name="nama_pemohon"], [name$="_nama_pemohon"]').val(nama);
        $('[name="riwayat_bantuan_flag"], [name$="_riwayat_bantuan_flag"]').val(riwayatLabel);
        $('[name="status_blacklist_flag"], [name$="_status_blacklist_flag"]').val(blacklist);

        if (isBlacklist || isPernahTerima) {
          isSbrBlocked = true;
          var alasan = [];
          if (isBlacklist) alasan.push('Status SBR: <strong>BLACKLIST</strong>');
          if (isPernahTerima) alasan.push('Riwayat Bantuan: <strong>' + riwayatLabel + '</strong>');

          $('[name="status_proses"], [name$="_status_proses"]').val('Gugur SBR').trigger('change');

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
          $('[name="status_proses"], [name$="_status_proses"]').val('Submitted').trigger('change');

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

    $(document).on('change', '[name="' + nikFieldId + '"], [name$="_' + nikFieldId + '"]', function() {
      cekSbrInstan();
    });

    $wrapBtn.closest('form').on('submit', function(e) {
      if (isSbrBlocked) {
        e.preventDefault();
        e.stopImmediatePropagation();
        $banner.fadeIn(150);
        $('html, body').animate({ scrollTop: $banner.offset().top - 100 }, 300);
        return false;
      }
    });

    $('[name="nominal_pengajuan"], [name$="_nominal_pengajuan"]').on('input', function() {
      var cleanVal = $(this).val().replace(/[^0-9.]/g, '');
      $(this).val(cleanVal);
    });
  });
</script>