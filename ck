<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Asesmen HOTS Sejarah Kelas XII - Master Platform Assessment CBT</title>
    
    <!-- React & Tailwind -->
    <script src="https://unpkg.com/react@18/umd/react.production.min.js" crossorigin></script>
    <script src="https://unpkg.com/react-dom@18/umd/react-dom.production.min.js" crossorigin></script>
    <script src="https://unpkg.com/@babel/standalone/babel.min.js"></script>
    <script src="https://cdn.tailwindcss.com"></script>
    
    <!-- html2pdf.js for Direct PDF Export -->
    <script src="https://cdnjs.cloudflare.com/ajax/libs/html2pdf.js/0.10.1/html2pdf.bundle.min.js"></script>

    <!-- Google Fonts -->
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800;900&family=Merriweather:wght@400;700;900&display=swap" rel="stylesheet">

    <style>
        body { font-family: 'Inter', sans-serif; transition: background-color 0.3s ease, color 0.3s ease; }
        h1, h2, h3, .serif { font-family: 'Merriweather', serif; }
        .fade-in { animation: fadeIn 0.4s ease-out forwards; }
        .slide-up { animation: slideUp 0.4s ease-out forwards; }
        @keyframes fadeIn { from { opacity: 0; } to { opacity: 1; } }
        @keyframes slideUp { from { opacity: 0; transform: translateY(20px); } to { opacity: 1; transform: translateY(0); } }
        
        .custom-scroll::-webkit-scrollbar { width: 6px; height: 6px; }
        .custom-scroll::-webkit-scrollbar-track { background: rgba(0,0,0,0.05); }
        .custom-scroll::-webkit-scrollbar-thumb { background: rgba(156, 163, 175, 0.5); border-radius: 10px; }
        .custom-scroll::-webkit-scrollbar-thumb:hover { background: rgba(107, 114, 128, 0.8); }

        @page { size: A4 landscape; margin: 0; }
        @media print {
            body { 
                background: white !important; 
                -webkit-print-color-adjust: exact !important; 
                print-color-adjust: exact !important;
                margin: 0 !important;
                padding: 0 !important;
            }
            .no-print { display: none !important; }
            #printable-certificate {
                position: fixed !important;
                left: 0 !important;
                top: 0 !important;
                width: 100vw !important;
                height: 100vh !important;
                margin: 0 !important;
                padding: 2.5rem 3.5rem !important;
                background: #ffffff !important;
                z-index: 999999 !important;
                display: flex !important;
                flex-direction: column !important;
                justify-content: space-between !important;
                box-sizing: border-box !important;
                page-break-inside: avoid !important;
                border: 8px double #1e293b !important;
            }
        }
    </style>
</head>
<body class="text-slate-800 antialiased min-h-screen flex flex-col bg-amber-50/50">
    <div id="root" class="flex-grow flex flex-col"></div>

    <script type="text/babel">
        const { useState, useEffect, useMemo, useRef } = React;

        // =========================================================================
        // ⚙️ KONFIGURASI UTAMA APLIKASI & GURU CONTROL PANEL
        // =========================================================================
        const APP_CONFIG = {
            subjectName: "Sejarah Indonesia",
            examTitle: "Evaluasi Sumatif HOTS Orde Lama",
            subtitle: "Dinamika Politik, Ekonomi, & Keberlanjutan Sejarah Indonesia (1950 - 1965)",
            schoolName: "SMA Cinta Kasih Tzu Chi",
            teacherName: "Tim Guru Sejarah",
            gradeFase: "Fase F / Kelas XII",
            
            modules: [
                { id: 1, title: "Modul 1: Demokrasi Liberal (1950–1959)", subtitle: "Parlementer & Instabilitas Kabinet", iconType: "landmark", gradient: "from-blue-500 to-indigo-600" },
                { id: 2, title: "Modul 2: Demokrasi Terpimpin (1959–1965)", subtitle: "Nasakom & Politik Luar Negeri", iconType: "swords", gradient: "from-amber-500 to-orange-600" },
                { id: 3, title: "Modul 3: Dinamika Ekonomi Orde Lama", subtitle: "Gunting Syafruddin hingga Sanering", iconType: "coins", gradient: "from-emerald-500 to-teal-600" },
                { id: 4, title: "Modul 4: Kausalitas, Perubahan & Keberlanjutan", subtitle: "Refleksi Masa Lalu ke Masa Depan", iconType: "rotate", gradient: "from-rose-500 to-pink-600" }
            ]
        };

        const DEFAULT_ADMIN_CONFIG = {
            adminPin: "admin123",
            requiredToken: "ordelama",
            examDurationMinutes: 90,
            passScore: 75,
            googleWebhookUrl: "",           // 🌐 URL Google Sheets Webhook Sync
            
            enableShuffleQuestions: true,    // 🔀 Saklar Acak Soal
            enableShuffleOptions: true,      // 🔀 Saklar Acak Opsi Jawaban
            enableReviewAnswers: true,       // Mode Review Jawaban & Pembahasan
            enableMultiFormat: true,         // Variasi Tipe Soal (Ganda, Kompleks, Benar/Salah)
            enableImageStimulus: true,       // Stimulus Gambar & Media HOTS
            enableDirectPdfDownload: true,   // Export PDF Direct Download
            enableRemedialMode: true,        // Batas KKM & Mode Remedial Soal Salah
            enableThemeToggle: true,         // Toggle Dark / Light Mode Interior
            enableShowScoreImmediately: true,// Tampilkan Nilai Langsung Saat Selesai
            enableShowCertificate: true,     // Izinkan Siswa Unduh Sertifikat PDF
            enableFlagQuestion: true,        // Izinkan Fitur Ragu-Ragu
            enableAntiCheat: true,           // Deteksi Switch Tab
            enableDisableRightClick: true,   // Anti-Right Click
            enableDisableInspect: true,      // Anti-Inspect Element (F12 / Ctrl+Shift+I)
            enableDisableSelection: true,    // Proteksi Seleksi Teks (Anti Copy-Paste)
            enableFullscreenMode: true       // Wajibkan Mode Layar Penuh (Fullscreen)
        };

        // =========================================================================
        // 📝 BANK SOAL DEFAULT 50 SOAL HOTS TKA KEMENDIKDASMEN - ORDE LAMA
        // =========================================================================
        const QUESTIONS_BANK = [
            // --- MODUL 1: DEMOKRASI LIBERAL (SOAL 1 - 13) ---
            {
                id: 1, type: 'single', moduleId: 1, category: 'Demokrasi Liberal',
                scenario: "Pada kurun waktu 1950–1959, Indonesia menerapkan UUDS 1950 dengan sistem kabinet parlementer. Selama 9 tahun terjadi pergantian 7 kabinet (Natsir, Sukiman, Wilopo, Ali I, Burhanuddin Harahap, Ali II, dan Djuanda). Rata-rata usia pemerintahan kabinet hanya bertahan sekitar 1 hingga 1,5 tahun.",
                imageUrl: "",
                question: "Berdasarkan stimulus di atas, analisis faktor utama yang menyebabkan tingginya frekuensi pergantian kabinet pada masa Demokrasi Liberal adalah...",
                options: [
                    "Adanya campur tangan militer yang terlalu dominan dalam menentukan susunan menteri kabinet",
                    "Sistem multi-partai tanpa partai mayoritas tunggal sehingga koalisi kabinet sangat rapuh terhadap mosi tidak percaya",
                    "Kegagalan total penyelenggaraan Pemilu 1955 dalam memilih wakil rakyat",
                    "Adanya larangan dari Presiden Soekarno bagi parpol untuk berkoalisi di parlemen",
                    "Tekanan ekonomi dari negara-negara Barat yang menghentikan bantuan modal"
                ],
                correctIndices: [1],
                explanation: "Sistem parlementer di bawah UUDS 1950 mengandalkan koalisi antar-partai di DPR. Karena tidak ada partai mayoritas tunggal, koalisi mudah retak saat perselisihan ideologis timbul, yang berujung mosi tidak percaya."
            },
            {
                id: 2, type: 'multiple', moduleId: 1, category: 'Demokrasi Liberal',
                scenario: "Pemilihan Umum pertama di Indonesia diselenggarakan pada tahun 1955 di bawah Kabinet Burhanuddin Harahap. Pemilu ini berhasil memilih anggota DPR (29 September 1955) dan anggota Konstituante (15 Desember 1955) dengan tingkat partisipasi pemilih mencapai lebih dari 90%.",
                imageUrl: "",
                question: "Manakah pernyataan berikut yang TEPAT menggambarkan capaian dan fakta sejarah dari Pemilu 1955? (Pilih lebih dari satu)",
                options: [
                    "Empat partai besar yang meraih suara terbanyak adalah PNI, Masyumi, NU, dan PKI",
                    "Pemilu berjalan sangat demokratis, aman, dan tertib meskipun stabilitas politik nasional sedang rentan",
                    "Hasil Pemilu 1955 langsung menghasilkan UUD baru yang menggantikan UUDS 1950",
                    "Menjadi bukti kemampuan bangsa Indonesia menyelenggarakan pesta demokrasi secara mandiri pasca-kemerdekaan"
                ],
                correctIndices: [0, 1, 3],
                explanation: "Pemilu 1955 menghasilkan 4 partai pemenang utama dan berjalan sangat tertib. Namun Konstituante yang terpilih gagal menghasilkan UUD baru karena kebuntuan penetapan dasar negara."
            },
            {
                id: 3, type: 'single', moduleId: 1, category: 'Konferensi Asia Afrika',
                scenario: "Pada bulan April 1955, Indonesia menjadi tuan rumah Konferensi Asia-Afrika (KAA) di Bandung. Konferensi ini dihadiri oleh 29 negara yang baru merdeka di Asia dan Afrika untuk merumuskan Dasasila Bandung yang menekankan penghormatan HAM, kedaulatan, dan penolakan kolonialisme.",
                imageUrl: "",
                question: "Dampak strategis penyelenggaraan KAA Bandung terhadap konstelasi politik global masa Perang Dingin adalah...",
                options: [
                    "Mendorong pembentukan aliansi militer baru untuk menandingi kekuatan NATO dan Pakta Warsawa",
                    "Melemahkan posisi Indonesia di PBB karena dituduh berpihak pada Blok Timur",
                    "Lahirnya semangat Solidaritas Asia-Afrika yang menjadi cikal bakal Gerakan Non-Blok (GNB)",
                    "Menghapuskan secara otomatis seluruh utang luar negeri negara-negara berkembang",
                    "Terjadinya integrasi ekonomi pasar bebas antara negara Asia dan Afrika"
                ],
                correctIndices: [2],
                explanation: "KAA 1955 menghasilkan Dasasila Bandung yang mengilhami pembentukan Gerakan Non-Blok (GNB) pada 1961 di Beograd untuk menolak polarisasi Blok Barat dan Blok Timur."
            },
            {
                id: 4, type: 'true_false', moduleId: 1, category: 'Dekrit Presiden 1959',
                scenario: "Dewan Konstituante yang dilantik sejak 1956 mengalami kebuntuan berlarut-larut dalam menyusun UUD baru karena perbedaan pandangan mendasar mengenai dasar negara (Pancasila vs Islam). Pada 5 Juli 1959, Presiden Soekarno mengeluarkan Dekrit Presiden.",
                imageUrl: "",
                question: "Benar atau Salah: Salah satu isi dari Dekrit Presiden 5 Juli 1959 adalah pembubaran DPR hasil Pemilu 1955 dan pembentukan UUD baru oleh Presiden.",
                options: ["Benar", "Salah"],
                correctIndices: [1],
                explanation: "SALAH. Dekrit 5 Juli 1959 membubarkan Dewan Konstituante (bukan DPR), memberlakukan kembali UUD 1945, serta membentuk MPRS dan DPAS."
            },
            {
                id: 5, type: 'single', moduleId: 1, category: 'Dekrit Presiden 1959',
                scenario: "Dekrit Presiden 5 Juli 1959 merupakan tindakan darurat presiden (staatsnoodrecht) untuk menyelamatkan negara dari krisis politik dan kebuntuan konstitusional.",
                imageUrl: "",
                question: "Ditinjau dari konsep perubahan dan keberlanjutan sejarah, Dekrit Presiden 5 Juli 1959 menandai...",
                options: [
                    "Berakhirnya era perjuangan fisik mempertahankan kemerdekaan Indonesia",
                    "Titik peralihan struktural dari sistem Demokrasi Parlementer ke sistem Demokrasi Terpimpin yang sentralistik",
                    "Awal dimulainya penerapan sistem ekonomi pasar bebas kapitalistik di Indonesia",
                    "Kembalinya Indonesia di bawah konstitusi RIS 1949",
                    "Penghapusan seluruh peranan partai politik dalam birokrasi pemerintahan"
                ],
                correctIndices: [1],
                explanation: "Dekrit Presiden 1959 mengubah fundamental tata negara Indonesia dari parlementer multi-partai menjadi Demokrasi Terpimpin yang berpusat pada Presiden Soekarno."
            },
            {
                id: 6, type: 'single', moduleId: 1, category: 'Demokrasi Liberal',
                scenario: "Jatuhnya Kabinet Sukiman pada tahun 1952 dipicu oleh adanya penandatanganan kerja sama bantuan ekonomi dan militer Mutual Security Act (MSA) antara Menteri Luar Negeri Achmad Soebardjo dan Duta Besar Amerika Serikat Merle Cochran.",
                imageUrl: "",
                question: "Penyebab utama timbulnya penolakan keras dari parlemen terhadap penandatanganan MSA oleh Kabinet Sukiman adalah...",
                options: [
                    "Kerja sama tersebut dinilai merugikan sektor perbankan swasta nasional",
                    "Penandatanganan MSA dianggap melanggar prinsip dasar politik luar negeri Bebas-Aktif karena menyertakan ikatan militer dengan Blok Barat",
                    "Amerika Serikat menolak memberikan pinjaman dana tunai kepada Indonesia",
                    "Adanya kecurigaan bahwa dana MSA digunakan untuk membiayai partai oposisi",
                    "Kesepakatan tersebut menyebabkan Indonesia diboikot oleh negara-negara Asia-Afrika"
                ],
                correctIndices: [1],
                explanation: "MSA mewajibkan negara penerima bantuan mendukung kepentingan keamanan Amerika Serikat. Hal ini dianggap parlemen menyimpang dari prinsip Bebas-Aktif yang menolak terikat aliansi militer Perang Dingin."
            },
            {
                id: 7, type: 'single', moduleId: 1, category: 'Demokrasi Liberal',
                scenario: "Pada masa Kabinet Wilopo (1952–1953), terjadi Peristiwa Tanjung Morawa di Sumatera Utara, yaitu bentrokan antara aparat kepolisian dan petani liar penyerobot tanah perkebunan milik pengusaha asing yang menelan korban jiwa.",
                imageUrl: "",
                question: "Dampak politik langsung dari Peristiwa Tanjung Morawa terhadap keberlangsungan Kabinet Wilopo adalah...",
                options: [
                    "Munculnya mosi tidak percaya dari Sarekat Tani Indonesia (Sakti) dan PNI yang mengarah pada pengembalian mandat kabinet kepada presiden",
                    "Dikeluarkannya undang-undang pembatasan kepemilikan tanah bagi warga asing",
                    "Pembubaran organisasi kepolisian daerah Sumatera Utara oleh presiden",
                    "Pengalihan kepemilikan perkebunan secara penuh kepada para petani lokal",
                    "Terjadinya pergantian Panglima Tentara Nasional Indonesia secara mendadak"
                ],
                correctIndices: [0],
                explanation: "Peristiwa Tanjung Morawa dimanfaatkan oleh pihak oposisi (termasuk friksi di internal koalisi) untuk mengajukan mosi tidak percaya, sehingga Kabinet Wilopo terpaksa mengembalikan mandatnya kepada Presiden."
            },
            {
                id: 8, type: 'multiple', moduleId: 1, category: 'Demokrasi Liberal',
                scenario: "Kabinet Ali Sastroamidjojo I (1953–1955) mencatatkan sejumlah prestasi internasional di tengah tantangan politik dalam negeri seperti persoalan pergantian KSAD (Peristiwa 17 Oktober 1952) dan gangguan keamanan daerah.",
                imageUrl: "",
                question: "Manakah yang TERMASUK pencapaian penting dari Kabinet Ali Sastroamidjojo I? (Pilih lebih dari satu)",
                options: [
                    "Penyelenggaraan Konferensi Asia-Afrika (KAA) di Bandung pada tahun 1955",
                    "Inisiasi penyelenggaraan Konferensi Bogor (1954) sebagai persiapan KAA",
                    "Penandatanganan pembatalan hubungan Uni Indonesia-Belanda secara sepihak oleh parlemen",
                    "Penyelenggaraan Pemilu pertama tahun 1955 secara tuntas hingga pelantikan parlemen"
                ],
                correctIndices: [0, 1, 2],
                explanation: "Kabinet Ali I berhasil menginisiasi Konferensi Bogor 1954, menyelenggarakan KAA 1955, dan membatalkan Uni Indonesia-Belanda. Namun pelaksanaan teknis Pemilu 1955 dituntaskan oleh Kabinet Burhanuddin Harahap."
            },
            {
                id: 9, type: 'single', moduleId: 1, category: 'Separatisme Orde Lama',
                scenario: "Pada era Demokrasi Liberal, timbul kekecewaan di beberapa daerah (Sumatera dan Sulawesi) terhadap pemerintah pusat terkait alokasi anggaran pembangunan yang dianggap tidak adil, yang bermuara pada berdirinya Dewan Banteng, Dewan Gajah, dan pemberontakan PRRI/Permesta pada tahun 1958.",
                imageUrl: "",
                question: "Analisis kausalitas yang tepat mengenai akar penyebab timbulnya gerakan PRRI/Permesta adalah...",
                options: [
                    "Ketimpangan hubungan ekonomi-politik antara pusat dan daerah serta kekhawatiran meluasnya pengaruh PKI dalam pemerintahan",
                    "Keinginan para pimpinan militer daerah untuk mendirikan negara Islam yang terpisah dari NKRI",
                    "Dukungan penuh dari pemerintah Uni Soviet untuk menggulingkan Presiden Soekarno",
                    "Penolakan daerah terhadap hasil perolehan suara Pemilu 1955 di tingkat nasional",
                    "Kegagalan pembentukan Angkatan Perang Republik Indonesia Serikat (APRIS)"
                ],
                correctIndices: [0],
                explanation: "PRRI/Permesta dipicu oleh rasa ketidakadilan alokasi anggaran pembangunan pusat-daerah, serta kekhawatiran para perwira militer daerah terhadap menguatnya posisi PKI di lingkaran pemerintahan Soekarno."
            },
            {
                id: 10, type: 'true_false', moduleId: 1, category: 'Demokrasi Liberal',
                scenario: "Kabinet Djuanda (Kabinet Karya) dilantik pada 9 April 1957 sebagai *zaken kabinet* (kabinet ahli) yang tidak bertumpu pada dukungan partai politik tertentu di parlemen.",
                imageUrl: "",
                question: "Benar atau Salah: Deklarasi Djuanda yang dicetuskan pada 13 Desember 1957 berhasil memperluas wilayah laut teritorial Indonesia dari 3 mil laut menjadi 12 mil laut diukur dari garis pantai pulau terluar.",
                options: ["Benar", "Salah"],
                correctIndices: [0],
                explanation: "BENAR. Deklarasi Djuanda 13 Desember 1957 menggantikan Territoriale Zee en Maritieme Kringen Ordonnantie 1939 (3 mil) menjadi 12 mil laut serta menetapkan konsep negara kepulauan (Archipelagic State)."
            },
            {
                id: 11, type: 'single', moduleId: 1, category: 'Demokrasi Liberal',
                scenario: "Deklarasi Djuanda tahun 1957 mengubah secara drastis wawasan kewilayahan laut Indonesia dari warisan hukum kolonial Belanda tahun 1939.",
                imageUrl: "",
                question: "Makna geopolitik terpenting dari Deklarasi Djuanda bagi keutuhan Negara Kesatuan Republik Indonesia adalah...",
                options: [
                    "Menjadikan laut di antara pulau-pulau Indonesia sebagai penghubung dan pemersatu wilayah nasional, bukan pemisah",
                    "Memudahkan peminjaman dana maritim dari Bank Dunia",
                    "Mengizinkan kapal perang asing berlayar bebas tanpa izin di perairan pedalaman Indonesia",
                    "Menghapuskan batas laut internasional di kawasan Asia Tenggara",
                    "Menyerahkan pengelolaan sumber daya laut Indonesia kepada badan serikat buruh"
                ],
                correctIndices: [0],
                explanation: "Sebelum Deklarasi Djuanda, laut antar pulau dianggap perairan internasional (3 mil dari daratan pulau). Deklarasi Djuanda menyatukan seluruh perairan antarpulau menjadi laut pedalaman NKRI."
            },
            {
                id: 12, type: 'single', moduleId: 1, category: 'Demokrasi Liberal',
                scenario: "Musyawarah Nasional (Munas) pada September 1957 dan Musyawarah Nasional Pembangunan (Munap) pada November 1957 diselenggarakan oleh pemerintah Kabinet Djuanda.",
                imageUrl: "",
                question: "Tujuan utama diselenggarakannya Munas dan Munap tahun 1957 tersebut adalah...",
                options: [
                    "Merumuskan undang-undang dasar baru pengganti UUDS 1950",
                    "Merekonsiliasi ketegangan antara pemerintah pusat dan daerah serta merumuskan tata kelola pembangunan nasional yang merata",
                    "Mempersiapkan pengumandangan konfrontasi militer terhadap Malaysia",
                    "Menentukan calon wakil presiden baru mendampingi Soekarno pasca-pengunduran diri Mohammad Hatta",
                    "Membentuk aliansi pakta pertahanan militer daerah"
                ],
                correctIndices: [1],
                explanation: "Munas dan Munap 1957 digelar untuk meredakan pergolakan daerah (gejala PRRI/Permesta) melalui perundingan alokasi anggaran pembangunan nasional yang lebih adil."
            },
            {
                id: 13, type: 'multiple', moduleId: 1, category: 'Demokrasi Liberal',
                scenario: "Pengunduran diri Mohammad Hatta sebagai Wakil Presiden pada 1 Desember 1956 membawa perubahan besar bagi iklim politik nasional pada akhir era Demokrasi Liberal.",
                imageUrl: "",
                question: "Manakah dampak politik dari mundurnya Dwitunggal (Soekarno-Hatta) pada tahun 1956? (Pilih lebih dari satu)",
                options: [
                    "Meningkatnya ketidakpuasan dan kekecewaan para tokoh dan perwira militer di wilayah luar Jawa",
                    "Keretakan simbol persatuan nasional yang memicu percepatan krisis disintegrasi di daerah",
                    "Pengangkatan mendadak Sultan Hamengkubuwono IX sebagai Wakil Presiden baru oleh parlemen",
                    "Memudarnya peran kontrol penyeimbang terhadap kepemimpinan Presiden Soekarno"
                ],
                correctIndices: [0, 1, 3],
                explanation: "Mundurnya Hatta melemahkan simbol Dwitunggal, memicu gejolak di luar Jawa yang mengagumi figur Hatta, dan menghilangkan figur pengontrol berimbang terhadap gaya kepemimpinan Soekarno."
            },

            // --- MODUL 2: DEMOKRASI TERPIMPIN (SOAL 14 - 26) ---
            {
                id: 14, type: 'single', moduleId: 2, category: 'Demokrasi Terpimpin',
                scenario: "Pada masa Demokrasi Terpimpin, Presiden Soekarno mencetuskan doktrin Nasakom (Nasionalisme, Agama, Komunisme) sebagai poros persatuan nasional. Dalam konstelasi politik praktis, terjadi persaingan sengit antara dua kekuatan utama penyokong dan penyeimbang kekuasaan presiden, yaitu TNI Angkatan Darat dan Partai Komunis Indonesia (PKI).",
                imageUrl: "",
                question: "Analisis yang paling tepat mengenai implikasi politik dari penerapan doktrin Nasakom dan segi tiga kekuasaan (Soekarno - TNI AD - PKI) tersebut adalah...",
                options: [
                    "Menciptakan stabilitas politik permanen tanpa gejolak hingga akhir era 1970-an",
                    "Terjadinya penguatan demokrasi berbasis musyawarah mufakat di tingkat parlemen",
                    "Meningkatnya ketegangan dan polarisasi ideologis yang sangat rentan memicu konflik politik nasional jika keseimbangan tersebut pecah",
                    "Terhapusnya peran militer dalam urusan politik dan birokrasi sipil",
                    "Keberhasilan Indonesia membentuk iklim investasi asing yang kondusif"
                ],
                correctIndices: [2],
                explanation: "Nasakom menempatkan TNI AD dan PKI dalam posisi berseberangan yang tajam di bawah payung kepemimpinan Soekarno, menciptakan gesekan laten yang amat rawan meledak saat timbul krisis."
            },
            {
                id: 15, type: 'multiple', moduleId: 2, category: 'Pembebasan Irian Barat',
                scenario: "Upaya pembatalan hasil KMB terkait Irian Barat melalui jalur diplomasi bilateral dengan Belanda selalu menemui jalan buntu. Pada 19 Desember 1961 di Yogyakarta, Presiden Soekarno mengumandangkan Tri Komando Rakyat (Trikora).",
                imageUrl: "",
                question: "Manakah tindakan yang TERMASUK dalam strategi perjuangan pembebasan Irian Barat oleh pemerintah Indonesia? (Pilih lebih dari satu)",
                options: [
                    "Pengumandangan Trikora dan pembentukan Komando Mandala yang dipimpin Mayjen Soeharto",
                    "Nasionalisasi perusahaan-perusahaan milik Belanda di Indonesia (seperti KPM dan De Javasche Bank)",
                    "Penandatanganan Perjanjian New York (1962) dengan bantuan fasilitasi Amerika Serikat",
                    "Penyerahan wilayah Irian Barat secara langsung dari Belanda ke pemerintah Indonesia tanpa perantara PBB"
                ],
                correctIndices: [0, 1, 2],
                explanation: "Pembebasan Irian Barat mengombinasikan konfrontasi ekonomi (nasionalisasi aset Belanda), militer (Trikora & Komando Mandala), serta diplomasi (Perjanjian New York 1962)."
            },
            {
                id: 16, type: 'single', moduleId: 2, category: 'Politik Luar Negeri',
                scenario: "Pada era Demokrasi Terpimpin, Indonesia mengusung konsep pembagian dunia menjadi dua poros: Oldefos (Old Established Forces - negara-negara imperialis Barat) dan Nefos (New Emerging Forces - negara-negara berkembang & sosialis yang anti-kolonialisme). Sejalan dengan ini, Indonesia menggelar proyek-proyek seperti pembangunan Gelora Bung Karno, Monas, dan penyelenggaraan Ganefo.",
                imageUrl: "",
                question: "Dampak ekonomi-politik utama dari pelaksanaan Politik Mercusuar dan penataan poros Jakarta-Peking (Nefos) tersebut adalah...",
                options: [
                    "Meningkatnya cadangan devisa negara karena hibah dari negara-negara Barat",
                    "Pengeluaran anggaran negara membengkak untuk proyek non-produktif sehingga memperparah defisit dan memicu hyperinflasi",
                    "Terwujudnya kemandirian ekonomi nasional secara instan tanpa bantuan utang luar negeri",
                    "Masuknya Indonesia menjadi anggota tetap Dewan Keamanan PBB",
                    "Penguatan hubungan diplomatik yang harmonis antara Indonesia dan Inggris di Asia Tenggara"
                ],
                correctIndices: [1],
                explanation: "Proyek Mercusuar menguras dana APBN dalam jumlah sangat besar di saat produksi perekonomian sedang merosot, memicu pencetakan uang baru yang berujung pada lonjakan inflasi ekstrem."
            },
            {
                id: 17, type: 'true_false', moduleId: 2, category: 'Konfrontasi Malaysia & PBB',
                scenario: "Pemerintah Indonesia menentang pembentukan Federasi Malaysia pada 1963 karena menganggapnya sebagai proyek neokolonialisme Inggris (Nekolim) yang mengancam revolusi Indonesia. Pada 7 Januari 1965, Indonesia secara resmi menyatakan keluar dari PBB.",
                imageUrl: "",
                question: "Benar atau Salah: Keputusan Indonesia keluar dari PBB pada tahun 1965 dipicu oleh diterimanya Malaysia sebagai anggota tidak tetap Dewan Keamanan PBB.",
                options: ["Benar", "Salah"],
                correctIndices: [0],
                explanation: "BENAR. Soekarno menarik Indonesia dari PBB sebagai protest atas terpilihnya Malaysia menjadi anggota tidak tetap Dewan Keamanan PBB."
            },
            {
                id: 18, type: 'single', moduleId: 2, category: 'Demokrasi Terpimpin',
                scenario: "Pidato Presiden Soekarno pada 17 Agustus 1959 yang berjudul 'Penemuan Kembali Revolusi Kita' kemudian ditetapkan oleh Dewan Pertimbangan Agung Sementara (DPAS) sebagai Garis-garis Besar Haluan Negara (GBHN) dengan nama Manifesto Politik (Manipol).",
                imageUrl: "",
                question: "Inti sari doktrin Manipol-USDEK yang menjadi landasan ideologis era Demokrasi Terpimpin mencakup...",
                options: [
                    "UUD 1945, Sosialisme Indonesia, Demokrasi Terpimpin, Ekonomi Terpimpin, dan Kepribadian Indonesia",
                    "UUDS 1950, Sistem Parlementer, Kapitalisme Lokal, Dekosialisasi, dan Kebudayaan Barat",
                    "Pancasila, Pasar Bebas, Federalisme, Otonomi Khusus, dan Privatisasi BUMN",
                    "Nasionalisme Radikal, Militerisme, Monarki Absolut, Sanering, dan Isolasi total",
                    "Trias Politika, Multi-Partai, Pasar Modal, Privatisasi, dan Hubungan Bilateral Barat"
                ],
                correctIndices: [0],
                explanation: "USDEK merupakan akronim dari: UUD 1945, Sosialisme Indonesia, Demokrasi Terpimpin, Ekonomi Terpimpin, dan Kepribadian Indonesia."
            },
            {
                id: 19, type: 'single', moduleId: 2, category: 'Demokrasi Terpimpin',
                scenario: "Pada bulan Maret 1960, Presiden Soekarno membubarkan DPR hasil Pemilu 1955 karena DPR menolak RAPBN yang diajukan oleh pemerintah. Sebagai gantinya, presiden membentuk DPR-Gotong Royong (DPR-GR).",
                imageUrl: "",
                question: "Tindakan pembubaran DPR hasil Pemilu 1955 dan pembentukan DPR-GR ditinjau dari prinsip UUD 1945 dinilai menyimpang karena...",
                options: [
                    "Presiden tidak memiliki kewenangan konstitusional untuk membubarkan DPR yang dipilih secara langsung oleh rakyat",
                    "DPR-GR dibentuk tanpa melibatkan perwakilan dari tokoh-tokoh militer",
                    "DPR hasil Pemilu 1955 belum genap bertugas selama 10 tahun",
                    "RAPBN yang diajukan pemerintah telah disetujui oleh Mahkamah Agung",
                    "Anggota DPR-GR dipilih langsung melalui pemungutan suara ulang di seluruh wilayah Indonesia"
                ],
                correctIndices: [0],
                explanation: "Menurut UUD 1945 asli, kedudukan Presiden dan DPR adalah sejajar. Presiden tidak berhak membubarkan DPR, sehingga pembubaran DPR hasil Pemilu 1955 merupakan penyimpangan konstitusional."
            },
            {
                id: 20, type: 'single', moduleId: 2, category: 'Demokrasi Terpimpin',
                scenario: "Sidang Umum MPRS III pada tahun 1963 mengeluarkan Ketetapan MPRS No. III/MPRS/1963 yang mengangkat Ir. Soekarno sebagai Presiden Seumur Hidup.",
                imageUrl: "",
                question: "Analisis terhadap implikasi Ketetapan MPRS No. III/1963 terhadap sistem ketatanegaraan Indonesia adalah...",
                options: [
                    "Mematikan mekanisme kontrol ketatanegaraan serta melanggar Pasal 7 UUD 1945 tentang masa jabatan presiden selama 5 tahun",
                    "Memperkuat kedudukan Mahkamah Agung sebagai lembaga judikatif independen",
                    "Mendorong percepatan pelaksanaan Pemilu berikutnya pada tahun 1968",
                    "Menjamin kepastian hukum dan transparansi pemilihan presiden secara berkala",
                    "Memungkinkan dilakukannya amandemen UUD 1945 secara terbuka oleh rakyat"
                ],
                correctIndices: [0],
                explanation: "Pengangkatan Presiden Seumur Hidup bertentangan dengan Pasal 7 UUD 1945 yang membatasi masa jabatan presiden selama 5 tahun per periode, mematikan siklus pergantian kepemimpinan berkala."
            },
            {
                id: 21, type: 'multiple', moduleId: 2, category: 'Pembebasan Irian Barat',
                scenario: "Setelah penandatanganan Perjanjian New York (15 Agustus 1962), wilayah Irian Barat tidak langsung diserahkan dari Belanda ke Indonesia, melainkan diproses melalui badan masa transisi PBB.",
                imageUrl: "",
                question: "Manakah fakta yang TEPAT mengenai mekanisme penyerahan Irian Barat sesuai Perjanjian New York? (Pilih lebih dari satu)",
                options: [
                    "Wilayah Irian Barat diserahkan sementara kepada badan pengawas PBB yaitu UNTEA (United Nations Temporary Executive Authority)",
                    "Indonesia diwajibkan menyelenggarakan Penentuan Pendapat Rakyat (PEPERA) sebelum akhir tahun 1969",
                    "Belanda diperbolehkan mempertahankan pangkalan militer tetap di Merauke",
                    "Pemerintah Indonesia resmi menerima kekuasaan atas Irian Barat dari UNTEA pada 1 Mei 1963"
                ],
                correctIndices: [0, 1, 3],
                explanation: "Sesuai Perjanjian New York 1962, Belanda menyerahkan Irian Barat ke UNTEA, lalu UNTEA menyerahkannya ke Indonesia pada 1 Mei 1963 dengan kewajiban menyelenggarakan PEPERA pada 1969."
            },
            {
                id: 22, type: 'single', moduleId: 2, category: 'Konfrontasi Malaysia',
                scenario: "Pada 3 Mei 1964 di Jakarta, Presiden Soekarno mengumandangkan Dwi Komando Rakyat (Dwikora) dalam rangka konfrontasi memprotes pembentukan Federasi Malaysia.",
                imageUrl: "",
                question: "Salah satu isi utama dari Dwi Komando Rakyat (Dwikora) adalah...",
                options: [
                    "Perhebat ketahanan revolusi Indonesia dan bantu perjuangan rakyat Malaya, Singapura, Sabah, Sarawak, dan Brunei untuk membubarkan negara boneka Malaysia",
                    "Rebut kembali Irian Barat dari tangan imperialis Belanda sebelum akhir tahun",
                    "Bubar Konstituante dan kembali ke UUD 1945",
                    "Nasionalisasikan seluruh aset maskapai penerbangan Inggris di Asia Tenggara",
                    "Hentikan seluruh perdagangan ekspor bahan mentah ke negara-negara Eropa"
                ],
                correctIndices: [0],
                explanation: "Dwikora berisi dua hal: (1) Perhebat ketahanan revolusi Indonesia, dan (2) Bantu perjuangan rakyat Malaya, Singapura, Sabah, Sarawak, Brunei membubarkan negara boneka Malaysia."
            },
            {
                id: 23, type: 'true_false', moduleId: 2, category: 'Demokrasi Terpimpin',
                scenario: "Pada era Demokrasi Terpimpin, Mahkamah Agung dijadikan bagian dari kementerian eksekutif di bawah UU No. 19 Tahun 1964, di mana Menteri Kehakiman dan Ketua MA diberi status menteri pembantu presiden.",
                imageUrl: "",
                question: "Benar atau Salah: Kebijakan menempatkan Ketua Mahkamah Agung sebagai bagian dari jajaran kabinet menteri merupakan bentuk penyimpangan terhadap prinsip independensi lembaga peradilan (trias politika).",
                options: ["Benar", "Salah"],
                correctIndices: [0],
                explanation: "BENAR. Menjadikan lembaga kehakiman/peradilan di bawah struktur eksekutif merusak independensi kekuasaan kehakiman dan melanggar prinsip pemisahan kekuasaan."
            },
            {
                id: 24, type: 'single', moduleId: 2, category: 'Politik Luar Negeri',
                scenario: "Pembentukan 'Poros Jakarta-Peking' (Indonesia - Republik Rakyat Tiongkok) pada awal tahun 1960-an mewarnai arah diplomasi Indonesia di panggung internasional.",
                imageUrl: "",
                question: "Dampak utama pembentukan Poros Jakarta-Peking terhadap keseimbangan politik dalam negeri Indonesia adalah...",
                options: [
                    "Meningkatnya angin segar dan posisi tawar politik PKI di dalam negeri serta merenggangkan hubungan Indonesia dengan negara-negara Barat",
                    "Masuknya Indonesia menjadi anggota pakta pertahanan militer SEATO",
                    "Penyelesaian sengketa perbatasan secara damai dengan seluruh tetangga",
                    "Menguatnya aliansi strategis antara TNI AD dan Partai Komunis Uni Soviet",
                    "Penurunan drastis pengaruh ideologi sosialisme di kalangan pemuda"
                ],
                correctIndices: [0],
                explanation: "Kedekatan diplomatik dengan RRT (Poros Jakarta-Peking) memperkuat posisi PKI dalam arena politik nasional sekaligus mengisolasi Indonesia dari negara-negara Barat."
            },
            {
                id: 25, type: 'single', moduleId: 2, category: 'Ganefo & Conefo',
                scenario: "Sebagai tandingan dari Olimpiade yang dianggap dikuasai oleh negara-negara Oldefos, Indonesia menyelenggarakan Games of the New Emerging Forces (Ganefo) di Jakarta pada November 1963.",
                imageUrl: "",
                question: "Langkah penyelenggaraan Ganefo mencerminkan pelaksanaan politik luar negeri Indonesia yang...",
                options: [
                    "Berorientasi pada diplomasi mercusuar berbasis ideologi radikal anti-imperialisme (Nefos)",
                    "Sangat bergantung pada bantuan modal pinjaman International Monetary Fund (IMF)",
                    "Menerapkan prinsip kebebasan penuh tanpa mengindahkan urusan internasional",
                    "Berusaha merangkul Blok Barat untuk mengalahkan dominasi Uni Soviet",
                    "Memprioritaskan integrasi ekonomi kawasan pasar tunggal Asia Tenggara"
                ],
                correctIndices: [0],
                explanation: "Ganefo adalah wujud diplomasi mercusuar Soekarno untuk menggalang persatuan negara-negara berkembang dan sosialis (Nefos) menantang dominasi Barat di bidang olahraga dan kebudayaan."
            },
            {
                id: 26, type: 'multiple', moduleId: 2, category: 'Demokrasi Terpimpin',
                scenario: "Struktur pemerintahan Demokrasi Terpimpin diwarnai dengan pembentukan lembaga-lembaga ekstra-konstitusional seperti DPAS, MPRS, dan Front Nasional.",
                imageUrl: "",
                question: "Manakah karakteristik utama tata pemerintahan pada era Demokrasi Terpimpin? (Pilih lebih dari satu)",
                options: [
                    "Pemberlakuan konsep Nasakom sebagai tolok ukur loyalitas politik kebangsaan",
                    "Dominasi peranan Presiden Soekarno dalam pengambilan seluruh keputusan strategis negara",
                    "Meningkatnya kebebasan pers dan persaingan terbuka partai politik",
                    "Meluasnya peranan ABRI/militer dalam bidang politik sipil melalui konsep Dwikasertaan (Dwifungsi)"
                ],
                correctIndices: [0, 1, 3],
                explanation: "Demokrasi Terpimpin ditandai oleh doktrin Nasakom, sentralisasi kekuasaan di tangan Presiden, penyempitan kebebasan pers, dan meluasnya peran politik militer (Dwifungsi)."
            },

            // --- MODUL 3: DINAMIKA EKONOMI ORDE LAMA (SOAL 27 - 38) ---
            {
                id: 27, type: 'single', moduleId: 3, category: 'Ekonomi Orde Lama',
                scenario: "Pada Maret 1950, Menteri Keuangan Syafruddin Prawiranegara mengambil kebijakan moneter ekstrem yang dikenal sebagai 'Gunting Syafruddin'. Kebijakan ini menginstruksikan pemotongan fisik lembaran uang kertas NICA dan De Javasche Bank bernilai Rp 5,00 ke atas menjadi dua bagian.",
                imageUrl: "",
                question: "Tujuan utama pemerintah mengeluarkan kebijakan 'Gunting Syafruddin' pada awal masa Demokrasi Liberal adalah...",
                options: [
                    "Mengganti seluruh mata uang Indonesia dengan mata uang Dolar Amerika Serikat",
                    "Menyedot kelebihan uang beredar guna menekan inflasi sekaligus menutup defisit anggaran pemerintah pasca-KMB",
                    "Memberikan subsidi cuma-cuma kepada pengusaha asing yang beroperasi di Jawa",
                    "Menghapuskan utang luar negeri Indonesia kepada pemerintah Belanda",
                    "Memaksa masyarakat menyimpan seluruh uangnya di bank-bank swasta"
                ],
                correctIndices: [1],
                explanation: "Gunting Syafruddin mengurangi jumlah uang beredar di masyarakat guna menekan inflasi dan menutup defisit anggaran kas negara pasca-KMB."
            },
            {
                id: 28, type: 'single', moduleId: 3, category: 'Ekonomi Orde Lama',
                scenario: "Pada masa Kabinet Natsir (1950–1951), Menteri Perdagangan Sumitro Djojohadikusumo merancang 'Gerakan Benteng'. Program ini memberikan bantuan kredit khusus dan lisensi impor eksklusif kepada pengusaha pribumi agar mampu bersaing dengan pengusaha non-pribumi dan asing.",
                imageUrl: "",
                question: "Evaluasi sejarah menunjukkan bahwa Program Gerakan Benteng mengalami kegagalan. Penyebab utama kegagalan program tersebut adalah...",
                options: [
                    "Pemerintah tidak menyediakan dana kredit sama sekali bagi pengusaha pribumi",
                    "Banyak pengusaha pribumi menyalahgunakan lisensi dengan menjualnya kepada pengusaha non-pribumi (praktik 'Kabinet Ali-Baba')",
                    "Ditolaknya program tersebut oleh DPR hasil Pemilu 1955",
                    "Adanya larangan dari Bank Dunia bagi pemerintah Indonesia untuk membantu pengusaha lokal",
                    "Persaingan yang ketat akibat masuknya barang impor dari Uni Soviet"
                ],
                correctIndices: [1],
                explanation: "Banyak pengusaha pribumi tidak memanfaatkan lisensi impor untuk kegiatan usaha produktif, melainkan memindah-tangankan/menjual lisensi tersebut kepada pengusaha non-pribumi (praktik Ali-Baba)."
            },
            {
                id: 29, type: 'multiple', moduleId: 3, category: 'Sanering & Hyperinflasi',
                scenario: "Kondisi perekonomian Indonesia pada kurun waktu 1963–1965 mencapai titik terendah. Laju inflasi membumbung tinggi hingga menyentuh angka lebih dari 600% per tahun (hyperinflasi), harga bahan pokok melonjak tajam, dan terjadi kelangkaan pangan di berbagai daerah.",
                imageUrl: "",
                question: "Manakah faktor-faktor yang berkontribusi terhadap krisis ekonomi ekstrim dan hyperinflasi di akhir masa Orde Lama tersebut? (Pilih lebih dari satu)",
                options: [
                    "Percetakan uang secara masif tanpa diimbangi cadangan devisa untuk membiayai proyek mercusuar & konfrontasi",
                    "Pemutusan bantuan ekonomi dan pinjaman modal dari negara-negara Barat dan lembaga donor internasional",
                    "Keberhasilan program pendaftaran investasi swasta asing dalam skala besar",
                    "Kegagalan pelaksanaan Deklarasi Ekonomi (Dekon) dalam memulihkan sektor produksi komoditas ekspor"
                ],
                correctIndices: [0, 1, 3],
                explanation: "Hyperinflasi 1965 diakibatkan oleh percetakan uang tanpa kendali untuk proyek Mercusuar/militer, pemutusan bantuan donor Barat, dan gagalnya program Dekon merangsang ekspor."
            },
            {
                id: 30, type: 'single', moduleId: 3, category: 'Nasionalisasi Bank',
                scenario: "Pada tahun 1951, pemerintah Indonesia melakukan pembuatan undang-undang untuk menasionalisasi De Javasche Bank dan mengubah statusnya menjadi Bank Indonesia melalui UU No. 11 Tahun 1953.",
                imageUrl: "",
                question: "Tujuan strategis nasionalisasi De Javasche Bank menjadi Bank Indonesia adalah...",
                options: [
                    "Membentuk bank sentral nasional yang berwenang mengatur serta mengawasi tata kelola moneter dan perbankan Indonesia secara mandiri",
                    "Menyita seluruh simpanan tabungan milik warga negara asing untuk modal perang",
                    "Memindahkan kantor pusat perbankan dari Jakarta ke Amsterdam",
                    "Menghapuskan fungsi mata uang Rupiah dan menggantinya dengan gulden",
                    "Membatasi pengeluaran modal usaha bagi sektor usaha mikro kecil"
                ],
                correctIndices: [0],
                explanation: "Nasionalisasi De Javasche Bank pada 1953 bertujuan mendirikan Bank Sentral nasional (Bank Indonesia) yang independen dalam mengedarkan uang dan mengatur kebijakan moneter negara."
            },
            {
                id: 31, type: 'single', moduleId: 3, category: 'Sistem Ali-Baba',
                scenario: "Sistem Ekonomi Ali-Baba diprakarsai oleh Menteri Perekonomian Mr. Iskaq Tjokrohadisurjo pada masa Kabinet Ali Sastroamidjojo I.",
                imageUrl: "",
                question: "Konsep utama yang diusung dalam Sistem Ekonomi Ali-Baba adalah...",
                options: [
                    "Bentuk kerja sama kemitraan antara pengusaha pribumi ('Ali') dan pengusaha non-pribumi ('Baba') di mana pengusaha pribumi memegang peranan kepemimpinan",
                    "Nasionalisasi seluruh aset perkebunan karet milik perusahaan swasta Inggris",
                    "Pemberian jaminan dana pensiun bagi para pekerja buruh manufaktur",
                    "Penghentian transaksi jual beli menggunakan valuta asing di seluruh wilayah Indonesia",
                    "Pembentukan serikat buruh gabungan di bawah pengawasan kementerian pekerja"
                ],
                correctIndices: [0],
                explanation: "Sistem Ali-Baba bertujuan memajukan pengusaha pribumi ('Ali') dengan mewajibkan pengusaha non-pribumi ('Baba') bekerja sama mendidik dan menampung tenaga kerja pribumi."
            },
            {
                id: 32, type: 'single', moduleId: 3, category: 'Nasionalisasi Aset Belanda',
                scenario: "Sebagai reaksi atas penolakan Belanda mengembalikan Irian Barat di forum PBB, pada bulan Desember 1957 para buruh mengambil alih perusahaan-perusahaan milik Belanda di Indonesia (seperti KPM dan perkebunan), yang kemudian disahkan oleh pemerintah melalui PP No. 23 Tahun 1958 tentang Nasionalisasi Perusahaan Belanda.",
                imageUrl: "",
                question: "Dampak jangka pendek terhadap perekonomian nasional dari nasionalisasi pengambilalihan perusahaan Belanda tahun 1957-1958 tersebut adalah...",
                options: [
                    "Terjadinya kelumpuhan sementara pada distribusi logistik dan perhubungan antarpulau akibat larinya kapal-kapal KPM Belanda",
                    "Peningkatan pesat cadangan mata uang devisa asing di bank sentral",
                    "Penurunan harga bahan pokok pangan sebesar 50% di pasar tradisional",
                    "Masuknya gelombang arus modal investasi baru dari negara-negara Eropa",
                    "Terwujudnya stabilitas harga barang impor secara instan"
                ],
                correctIndices: [0],
                explanation: "Pengambilalihan perusahaan pelayaran Belanda (KPM) menyebabkan penarikan kapal-kapal Belanda dari perairan Indonesia, sehingga melumpuhkan lalu lintas perhubungan logistik antarpulau secara mendadak."
            },
            {
                id: 33, type: 'true_false', moduleId: 3, category: 'Sanering Mata Uang',
                scenario: "Pada 25 Agustus 1959, pemerintah melakukan kebijakan sanering moneter dengan memotong nilai mata uang kertas Rp 500 menjadi Rp 50 dan Rp 1.000 menjadi Rp 100, serta membekukan simpanan di bank di atas Rp 25.000.",
                imageUrl: "",
                question: "Benar atau Salah: Kebijakan sanering tahun 1959 berhasil menurunkan laju inflasi secara permanen dan meningkatkan daya beli rakyat kecil.",
                options: ["Benar", "Salah"],
                correctIndices: [1],
                explanation: "SALAH. Sanering 1959 gagal menanggulangi inflasi karena tidak diimbangi penghematan anggaran belanja pemerintah. Krisis likuiditas justru memukul pedagang kecil dan memperburuk iklim ekonomi."
            },
            {
                id: 34, type: 'single', moduleId: 3, category: 'Deklarasi Ekonomi (Dekon)',
                scenario: "Pada 28 Maret 1963, Presiden Soekarno mencanangkan Deklarasi Ekonomi (Dekon) di Jakarta sebagai landasan penataan ekonomi Terpimpin berdikari (berdiri di atas kaki sendiri).",
                imageUrl: "",
                question: "Tujuan teoretis yang ingin dicapai melalui peluncuran Deklarasi Ekonomi (Dekon) adalah...",
                options: [
                    "Menciptakan ekonomi yang bersifat nasional, demokratis, dan bebas dari sisa-sisa imperialisme untuk menuju masyarakat sosialis Indonesia",
                    "Mendorong privatisasi seluruh BUMN kepada perusahaan multinasional asing",
                    "Mengintegrasikan pasar uang Indonesia dengan bursa saham Wall Street",
                    "Mengganti mata uang Rupiah dengan mata uang bersama kawasan Nefos",
                    "Menghapuskan sistem perpajakan di sektor perdagangan pertanian"
                ],
                correctIndices: [0],
                explanation: "Dekon bertujuan mewujudkan struktur ekonomi nasional-demokratis berdikari yang bersih dari imperialisme sebagai tahap awal menuju masyarakat sosialis Indonesia."
            },
            {
                id: 35, type: 'multiple', moduleId: 3, category: 'Ekonomi Terpimpin',
                scenario: "Dalam prakteknya, pelaksanaan Dekon 1963 menemui kegagalan dan justru memperparah keterpurukan ekonomi Indonesia.",
                imageUrl: "",
                question: "Manakah faktor yang menyebabkan kegagalan pelaksanaan Deklarasi Ekonomi (Dekon)? (Pilih lebih dari satu)",
                options: [
                    "Penanganan masalah ekonomi dipengaruhi oleh pertimbangan politik dan prioritas proyek konfrontasi Dwikora",
                    "Pemerintah gagal memperoleh pinjaman modal dari IMF akibat penghentian hubungan diplomasi",
                    "Terjadinya penolakan total dari kelompok buruh tani di pedesaan",
                    "Penerbitan Peraturan 26 Mei yang bertentangan dengan Dekon sehingga menimbulkan penolakan politik dari pihak PKI"
                ],
                correctIndices: [0, 1, 3],
                explanation: "Dekon gagal karena ekonomi disubordinasikan oleh kepentingan politik/konfrontasi, penolakan PKI atas Peraturan 26 Mei, serta isolasi dari lembaga keuangan internasional (IMF)."
            },
            {
                id: 36, type: 'single', moduleId: 3, category: 'Sanering 1965',
                scenario: "Pada 13 Desember 1965, pemerintah mengeluarkan Penetapan Presiden No. 27 Tahun 1965 tentang penerbitan uang kertas baru Rupiah, di mana nilai Rp 1.000 uang lama ditukarkan dengan Rp 1 (Rp baru).",
                imageUrl: "",
                question: "Latar belakang utama dikeluarkannya sanering moneter dan redenominasi uang pada Desember 1965 adalah...",
                options: [
                    "Kondisi hyperinflasi yang telah mencapai puncak serta upaya penyederhanaan pecahan uang beredar yang nilainya sangat merosot",
                    "Peringatan ulang tahun kemerdekaan Republik Indonesia ke-20",
                    "Memenuhi syarat dari Bank Pembangunan Asia (ADB) bagi pinjaman hibah",
                    "Mengganti seluruh desain uang bergambar pahlawan nasional",
                    "Memberikan dorongan insentif eksklusif kepada perusahaan impor modal asing"
                ],
                correctIndices: [0],
                explanation: "Sanering Desember 1965 (1.000 uang lama = 1 Rupiah baru) dipicu oleh hyperinflasi parah di mana angka nominal transaksi sudah tidak praktis lagi akibat kemerosotan nilai mata uang."
            },
            {
                id: 37, type: 'single', moduleId: 3, category: 'Dana Revolusi',
                scenario: "Pada masa Demokrasi Terpimpin, pemerintah membentuk 'Dana Revolusi' yang dikelola langsung oleh Menteri Perbankan Sentral Yusuf Muda Dalam untuk membiayai proyek-proyek khusus presiden.",
                imageUrl: "",
                question: "Penyalahgunaan tata kelola Dana Revolusi pada akhir era Orde Lama berdampak pada...",
                options: [
                    "Meluasnya praktik korupsi, maraknya lisensi konsesi impor ilegal, dan semakin dalamnya defisit keuangan negara",
                    "Keberhasilan pembangunan ribuan sekolah dasar di seluruh daerah terpencil",
                    "Pelunasan seluruh utang luar negeri Indonesia kepada Uni Soviet",
                    "Terwujudnya swasembada beras secara nasional pada tahun 1965",
                    "Peningkatan cadangan emas murni murni di dalam kas Bank Indonesia"
                ],
                correctIndices: [0],
                explanation: "Penyaluran Dana Revolusi tanpa pengawasan ketat parlemen menjadi ladang penyelewengan, korupsi lisensi impor, serta pembengkakan defisit anggaran kas negara."
            },
            {
                id: 38, type: 'true_false', moduleId: 3, category: 'Ekonomi Orde Lama',
                scenario: "Krisis ekonomi 1965 ditandai dengan kelangkaan barang kebutuhan pokok (seperti beras, minyak goreng, dan garam) yang menyebabkan antrean panjang warga di berbagai kota besar.",
                imageUrl: "",
                question: "Benar atau Salah: Kondisi krisis ekonomi parah dan kelangkaan bahan pokok tahun 1965–1966 menjadi salah satu pemicu utama lahirnya aksi demonstrasi besar-besaran mahasiswa (Tritura).",
                options: ["Benar", "Salah"],
                correctIndices: [0],
                explanation: "BENAR. Penderitaan rakyat akibat krisis moneter dan kelangkaan pangan menjadi pendorong utama meletusnya aksi massa mahasiswa yang menuntut 'Turunkan Harga / Perbaiki Ekonomi' dalam Tritura."
            },

            // --- MODUL 4: KAUSALITAS, PERUBAHAN & KEBERLANJUTAN SEJARAH (SOAL 39 - 50) ---
            {
                id: 39, type: 'single', moduleId: 4, category: 'Perubahan & Keberlanjutan',
                scenario: "Jika kita menganalisis benang merah sejarah Indonesia dari masa mempertahankan kemerdekaan (1945–1949) berlanjut ke masa Orde Lama (1950–1965), terdapat unsur keberlanjutan (continuity) yang konsisten dalam prinsip politik luar negeri Indonesia.",
                imageUrl: "",
                question: "Bentuk keberlanjutan prinsip utama yang tetap dipertahankan oleh pemerintah Indonesia sepanjang era Orde Lama adalah...",
                options: [
                    "Penerapan sistem pemerintahan parlementer ala Eropa Barat secara konsisten",
                    "Komitmen menjaga politik luar negeri Bebas-Aktif dan penolakan terhadap penjajahan dalam segala bentuknya",
                    "Ketergantungan ekonomi yang permanen terhadap bantuan dana pinjaman dari Belanda",
                    "Pemberlakuan hukum adat tradisional sebagai satu-satunya hukum pidana nasional",
                    "Penolakan terhadap segala bentuk perundingan diplomasi internasional"
                ],
                correctIndices: [1],
                explanation: "Meskipun terjadi perubahan sistem pemerintahan dari Parlementer ke Terpimpin, garis politik luar negeri Bebas-Aktif dan antikolonialisme terus menjadi pegangan diplomasi Indonesia."
            },
            {
                id: 40, type: 'single', moduleId: 4, category: 'Kausalitas Sejarah',
                scenario: "Peristiwa G30S/PKI pada September 1965 memicu krisis politik dahsyat. Di tengah kondisi ekonomi yang porak-poranda akibat hyperinflasi, gelombang demonstrasi mahasiswa dan masyarakat yang tergabung dalam KAMI/KAPI menggemakan Tiga Tuntutan Rakyat (Tritura) pada Januari 1966.",
                imageUrl: "",
                question: "Berdasarkan hubungan kausalitas sejarah, salah satu isi Tritura yang mencerminkan tuntutan mendesak rakyat atas krisis ekonomi Orde Lama adalah...",
                options: [
                    "Nasionalisasi seluruh aset perusahaan asing di Indonesia",
                    "Turunkan Harga bahan-bahan pokok / perbaiki ekonomi",
                    "Pembentukan partai politik baru bagi mahasiswa",
                    "Pengembalian Indonesia menjadi anggota PBB",
                    "Pelaksanaan Pemilu langsung untuk memilih Presiden"
                ],
                correctIndices: [1],
                explanation: "Tritura 1966 terdiri dari 3 poin: Pembubaran PKI, Pembersihan Kabinet Dwikora dari unsur PKI, dan Turunkan Harga / Perbaiki Ekonomi."
            },
            {
                id: 41, type: 'true_false', moduleId: 4, category: 'Refleksi Pembelajaran Sejarah',
                scenario: "Pengalaman sejarah masa Orde Lama menunjukkan bahwa dinamika politik yang tidak stabil serta pengabaian terhadap prinsip-prinsip tata kelola ekonomi yang sehat dapat melumpuhkan stabilitas nasional dan mengorbankan kesejahteraan masyarakat luas.",
                imageUrl: "",
                question: "Benar atau Salah: Pembelajaran kausalitas sejarah Orde Lama membuktikan bahwa pembangunan ekonomi suatu bangsa tidak memerlukan stabilitas politik nasional yang kondusif.",
                options: ["Benar", "Salah"],
                correctIndices: [1],
                explanation: "SALAH. Pembelajaran sejarah Orde Lama justru membuktikan bahwa stabilitas politik dan keharmonisan nasional merupakan prasyarat mutlak bagi keberlanjutan pembangunan ekonomi."
            },
            {
                id: 42, type: 'single', moduleId: 4, category: 'Supersemar 1966',
                scenario: "Pada 11 Maret 1966, Presiden Soekarno menandatangani Surat Perintah Sebelas Maret (Supersemar) di Bogor yang ditujukan kepada Letjen Soeharto (Menteri/Panglima Angkatan Darat).",
                imageUrl: "",
                question: "Fungsi dan mandat utama yang diberikan dalam dokumen Supersemar adalah...",
                options: [
                    "Mengambil segala tindakan yang dianggap perlu untuk menjamin keamanan, ketenangan, dan kesetabilan jalannya pemerintahan serta jalannya Revolusi",
                    "Mengangkat Letjen Soeharto sebagai Presiden Republik Indonesia secara permanen",
                    "Membubarkan Mahkamah Agung dan DPR-GR",
                    "Menyatakan pembatalan secara sepihak atas seluruh hasil Pemilu 1955",
                    "Mengubah konstitusi UUD 1945 menjadi UUD RIS"
                ],
                correctIndices: [0],
                explanation: "Supersemar berisi instruksi presiden kepada Letjen Soeharto untuk mengambil tindakan yang dianggap perlu guna memulihkan keamanan, ketertiban, dan stabilitas pemerintahan."
            },
            {
                id: 43, type: 'single', moduleId: 4, category: 'Supersemar 1966',
                scenario: "Tindakan pertama yang diambil oleh Letjen Soeharto pada 12 Maret 1966 setelah menerima Supersemar adalah membubarkan Partai Komunis Indonesia (PKI) beserta ormas-ormasnya.",
                imageUrl: "",
                question: "Ditinjau dari kausalitas politik, dampak tindakan pembubaran PKI oleh pemegang Supersemar adalah...",
                options: [
                    "Terpenuhinya tuntutan pertama dari Tritura sekaligus menandai dimulainya pergeseran kekuasaan dari Orde Lama ke Orde Baru",
                    "Timbulnya perang saudara terbuka dengan negara-negara Blok Timur",
                    "Pengembalian Mohammad Hatta menjadi Wakil Presiden secara otomatis",
                    "Penghentian seluruh kegiatan eksplorasi minyak bumi di Indonesia",
                    "Pembentukan sistem multi-partai baru di parlemen"
                ],
                correctIndices: [0],
                explanation: "Pembubaran PKI pada 12 Maret 1966 merealisasikan poin pertama Tritura dan menjadi batu pijakan utama dalam transisi kepemimpinan politik menuju Orde Baru."
            },
            {
                id: 44, type: 'multiple', moduleId: 4, category: 'Tritura 1966',
                scenario: "Aksi demonstrasi mahasiswa yang tergabung dalam Kesatuan Aksi Mahasiswa Indonesia (KAMI) pada Januari 1966 mengguncang peta politik nasional.",
                imageUrl: "",
                question: "Manakah tiga tuntutan yang terangkum dalam Tri Tuntutan Rakyat (Tritura)? (Pilih lebih dari satu)",
                options: [
                    "Pembubaran PKI beserta ormas-ormasnya",
                    "Pembersihan Kabinet Dwikora dari unsur-unsur PKI",
                    "Penurunan harga bahan pokok / perbaikan perekonomian",
                    "Pelaksanaan Pemilihan Umum Presiden secara langsung"
                ],
                correctIndices: [0, 1, 2],
                explanation: "Tritura 1966 mencakup: (1) Bubarkan PKI, (2) Bersihkan Kabinet Dwikora dari unsur PKI, dan (3) Turunkan Harga / Perbaiki Ekonomi."
            },
            {
                id: 45, type: 'single', moduleId: 4, category: 'Kausalitas Sejarah',
                scenario: "Jatuhnya sistem Demokrasi Liberal pada tahun 1959 dan peralihan ke Demokrasi Terpimpin menunjukkan adanya pola perubahan struktural dalam sejarah ketatanegaraan Indonesia.",
                imageUrl: "",
                question: "Faktor kausalitas internal yang mendorong terjadinya perubahan dari Demokrasi Liberal ke Demokrasi Terpimpin adalah...",
                options: [
                    "Ketidakmampuan Dewan Konstituante menetapkan UUD baru dan instabilitas kabinet parlementer yang berkepanjangan",
                    "Invasi militer asing dari negara-negara tetangga ke wilayah Indonesia",
                    "Desakan dari PBB agar Indonesia menerapkan sistem presidential",
                    "Kemenangan mutlak satu partai tunggal dalam Pemilu 1955",
                    "Penemuan cadangan minyak baru di wilayah lepas pantai Jawa"
                ],
                correctIndices: [0],
                explanation: "Kebuntuan Konstituante dalam menyusun UUD baru serta kerapuhan kabinet parlementer yang berganti 7 kali dalam 9 tahun menjadi pemicu internal diterbitkannya Dekrit Presiden 1959 menuju Demokrasi Terpimpin."
            },
            {
                id: 46, type: 'single', moduleId: 4, category: 'Perubahan & Keberlanjutan',
                scenario: "Jika kita membandingkan kebijakan ekonomi era Demokrasi Terpimpin dengan era awal Orde Baru, terjadi perubahan mendasar dalam orientasi pembangunan nasional.",
                imageUrl: "",
                question: "Bentuk perubahan orientasi ekonomi paling mencolok dari Orde Lama ke Orde Baru adalah...",
                options: [
                    "Dari ekonomi tertutup (berdikari & anti-Barat) menjadi ekonomi terbuka yang merangkul investasi asing dan bantuan keuangan internasional (IMF/IGGI)",
                    "Dari ekonomi pasar bebas kapitalis menjadi ekonomi komando terpusat ala Uni Soviet",
                    "Dari fokus pertanian menjadi fokus penuh industri penerbangan antariksa",
                    "Dari penggunaan Rupiah menjadi penggunaan mata uang tunggal ASEAN",
                    "Dari sistem perpajakan terpusat menjadi penyerahan total pajak ke pemerintah daerah"
                ],
                correctIndices: [0],
                explanation: "Orde Lama mengusung ekonomi berdikari anti-imperialis yang terisolasi dari Barat. Orde Baru mengubah orientasi secara drastis menjadi ekonomi terbuka yang ramah investasi asing (UU PMA 1967) dan donor luar negeri (IGGI/IMF)."
            },
            {
                id: 47, type: 'true_false', moduleId: 4, category: 'Kausalitas Sejarah',
                scenario: "Dualisme kepemimpinan nasional antara Presiden Soekarno (Kepala Negara) dan Letjen Soeharto (Pengemban Supersemar) terjadi pada kurun waktu Maret 1966 hingga Maret 1967.",
                imageUrl: "",
                question: "Benar atau Salah: Dualisme kepemimpinan nasional berakhir setelah Sidang Istimewa MPRS Maret 1967 menarik mandat Presiden Soekarno dan mengangkat Letjen Soeharto sebagai Pejabat Presiden.",
                options: ["Benar", "Salah"],
                correctIndices: [0],
                explanation: "BENAR. Sidang Istimewa MPRS pada Maret 1967 melalui TAP MPRS No. XXXIII/MPRS/1967 mencabut mandat Presiden Soekarno dan menetapkan Letjen Soeharto sebagai Pejabat Presiden RI."
            },
            {
                id: 48, type: 'single', moduleId: 4, category: 'Refleksi Pembelajaran Sejarah',
                scenario: "Penyelenggaraan Pemilu 1955 pada era Demokrasi Liberal diakui oleh para sejarawan sebagai salah satu pemilu paling demokratis dan jujur dalam sejarah Indonesia, meskipun kondisi literasi masyarakat saat itu masih terbatas.",
                imageUrl: "",
                question: "Nilai keteladanan (pedagogis) yang dapat dipetik oleh generasi muda masa kini dari keberhasilan Pemilu 1955 adalah...",
                options: [
                    "Pentingnya menjunjung tinggi integritas, kejujuran, kesadaran kewarganegaraan, dan penghormatan atas perbedaan pendapat dalam berdemokrasi",
                    "Keharusan memenangi pemilu dengan cara menghalalkan segala cara dan politik uang",
                    "Mengutamakan kepentingan kelompok paham ideologi di atas persatuan bangsa",
                    "Menolak penggunaan teknologi dalam pemungutan suara",
                    "Membatasi hak pilih warga yang tinggal di pedesaan"
                ],
                correctIndices: [0],
                explanation: "Pemilu 1955 memberikan nilai keteladanan berharga bahwa demokrasi yang jujur, santun, dan berintegritas dapat terwujud apabila warga dan elit politik menjunjung tinggi etika kebangsaan."
            },
            {
                id: 49, type: 'single', moduleId: 4, category: 'Analisis Peristiwa',
                scenario: "Politik Luar Negeri Bebas-Aktif yang dicetuskan Mohammad Hatta pada 1948 ('Mendayung di antara Dua Karang') mengalami dinamika penafsiran sepanjang era Orde Lama.",
                imageUrl: "",
                question: "Kesimpulan analisis mengenai pergeseran penerapan politik luar negeri Indonesia pada era Demokrasi Terpimpin adalah...",
                options: [
                    "Terjadi pergeseran penafsiran di mana sikap 'Bebas-Aktif' cenderung condong ke Blok Timur/Sosialis melalui penggalangan Poros Jakarta-Peking",
                    "Penerapan politik Bebas-Aktif dijalankan secara pasif dengan mengisolasi diri dari seluruh organisasi dunia",
                    "Indonesia secara resmi bergabung menjadi anggota tetap ikatan pakta pertahanan militer NATO",
                    "Diplomasi Indonesia diserahkan penuh kepada keputusan Sekretaris Jenderal PBB",
                    "Terjadi penyerahan kedaulatan wilayah laut nasional kepada pelayaran internasional"
                ],
                correctIndices: [0],
                explanation: "Pada era Terpimpin, retorika anti-Nekolim dan konsep Nefos membawa diplomasi Indonesia condong mendekat ke Blok Timur (Poros Jakarta-Peking), bergeser dari netralitas awal politik Bebas-Aktif."
            },
            {
                id: 50, type: 'multiple', moduleId: 4, category: 'Refleksi Pembelajaran Sejarah',
                scenario: "Mempelajari sejarah dinamika pemerintahan masa Orde Lama memberikan pemahaman mendalam tentang keterkaitan antara masa lalu, masa kini, dan masa depan Indonesia.",
                imageUrl: "",
                question: "Manakah kesimpulan reflektif yang TEPAT dari pembelajaran Sejarah Orde Lama bagi pembangunan demokrasi Indonesia di masa depan? (Pilih lebih dari satu)",
                options: [
                    "Keseimbangan antara stabilitas politik dan kebebasan demokrasi harus dijaga agar tidak terjerumus dalam otoritarianisme maupun krisis kelembagaan",
                    "Pengelolaan keuangan dan ekonomi negara harus dilakukan secara transparan, akuntabel, dan disiplin guna mencegah inflasi parah",
                    "Konstitusi negara harus dihormati sebagai aturan tertinggi dan tidak boleh disimpangi demi kepentingan kekuasaan sesaat",
                    "Persatuan dan kesatuan bangsa lebih mudah dijaga jika pemerintah mengabaikan aspirasi pembangunan daerah"
                ],
                correctIndices: [0, 1, 2],
                explanation: "Pelajaran utama dari Orde Lama adalah pentingnya menjaga keseimbangan demokrasi-stabilitas, disiplin moneter-ekonomi, dan kepatuhan mutlak pada aturan konstitusional UUD."
            }
        ];

        const questionModuleMap = {
            1:1, 2:1, 3:1, 4:1, 5:1, 6:1, 7:1, 8:1, 9:1, 10:1, 11:1, 12:1, 13:1,
            14:2, 15:2, 16:2, 17:2, 18:2, 19:2, 20:2, 21:2, 22:2, 23:2, 24:2, 25:2, 26:2,
            27:3, 28:3, 29:3, 30:3, 31:3, 32:3, 33:3, 34:3, 35:3, 36:3, 37:3, 38:3,
            39:4, 40:4, 41:4, 42:4, 43:4, 44:4, 45:4, 46:4, 47:4, 48:4, 49:4, 50:4
        };

        // --- ANTI-INSPECT SECURITY: ENKRIPSI & DEKRIPSI KUNCI JAWABAN CLIENT-SIDE ---
        const encodeKeys = (indices) => {
            try {
                const arr = Array.isArray(indices) ? indices : [0];
                const str = JSON.stringify(arr);
                return btoa(encodeURIComponent(str).split('').reverse().join(''));
            } catch(e) {
                return '';
            }
        };

        const getCorrectKeys = (q) => {
            if (!q) return [0];
            if (q._securedKey) {
                try {
                    const rev = atob(q._securedKey).split('').reverse().join('');
                    return JSON.parse(decodeURIComponent(rev));
                } catch(e) {}
            }
            return q.correctIndices || [0];
        };

        const secureQuestionBank = (bankList) => {
            if (!Array.isArray(bankList)) return [];
            return bankList.map(q => {
                const keys = q.correctIndices || (q._securedKey ? getCorrectKeys(q) : [0]);
                const copy = { ...q, _securedKey: encodeKeys(keys) };
                delete copy.correctIndices;
                return copy;
            });
        };

        // --- HELPER UNTUK MENGACAK SOAL & OPSI JAWABAN ---
        const prepareShuffledQuestions = (bank, config) => {
            let list = JSON.parse(JSON.stringify(bank));
            if (config.enableShuffleQuestions) {
                list.sort(() => Math.random() - 0.5);
            }
            list = list.map(q => {
                const currentKeys = getCorrectKeys(q);
                if (config.enableShuffleOptions) {
                    const mapped = q.options.map((opt, idx) => ({
                        text: opt,
                        isCorrect: currentKeys.includes(idx)
                    }));
                    mapped.sort(() => Math.random() - 0.5);
                    const newOptions = mapped.map(m => m.text);
                    const newCorrectIndices = mapped
                        .map((m, newIdx) => m.isCorrect ? newIdx : -1)
                        .filter(idx => idx !== -1);
                    
                    const secured = { ...q, options: newOptions, _securedKey: encodeKeys(newCorrectIndices) };
                    delete secured.correctIndices;
                    return secured;
                } else {
                    const secured = { ...q, _securedKey: encodeKeys(currentKeys) };
                    delete secured.correctIndices;
                    return secured;
                }
            });
            return list;
        };

        // --- PROFESSIONAL LUCIDE-STYLE SVG ICONS SYSTEM ---
        const Check = ({ className = "w-4 h-4" }) => <svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="3" strokeLinecap="round" strokeLinejoin="round" className={className}><polyline points="20 6 9 17 4 12"/></svg>;
        const X = ({ className = "w-4 h-4" }) => <svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="3" strokeLinecap="round" strokeLinejoin="round" className={className}><path d="M18 6 6 18"/><path d="m6 6 18 18"/></svg>;
        const ArrowRight = ({ className = "w-4 h-4" }) => <svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" className={className}><path d="M5 12h14"/><path d="m12 5 7 7-7 7"/></svg>;
        const ArrowLeft = ({ className = "w-4 h-4" }) => <svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" className={className}><path d="m12 19-7-7 7-7"/><path d="M19 12H5"/></svg>;
        const Refresh = ({ className = "w-4 h-4" }) => <svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" className={className}><path d="M21 12a9 9 0 0 0-9-9 9.75 9.75 0 0 0-6.74 2.74L3 8"/><path d="M3 3v5h5"/><path d="M3 12a9 9 0 0 0 9 9 9.75 9.75 0 0 0 6.74-2.74L21 16"/><path d="M16 16h5v5"/></svg>;
        const Award = ({ className = "w-4 h-4" }) => <svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" className={className}><circle cx="12" cy="8" r="6"/><path d="M15.477 12.89 17 22l-5-3-5 3 1.523-9.11"/></svg>;
        const User = ({ className = "w-4 h-4" }) => <svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" className={className}><path d="M19 21v-2a4 4 0 0 0-4-4H9a4 4 0 0 0-4 4v2"/><circle cx="12" cy="7" r="4"/></svg>;
        const Settings = ({ className = "w-4 h-4" }) => <svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" className={className}><circle cx="12" cy="12" r="3"/><path d="M19.4 15a1.65 1.65 0 0 0 .33 1.82l.06.06a2 2 0 0 1 0 2.83 2 2 0 0 1-2.83 0l-.06-.06a1.65 1.65 0 0 0-1.82-.33 1.65 1.65 0 0 0-1 1.51V21a2 2 0 0 1-2 2 2 2 0 0 1-2-2v-.09A1.65 1.65 0 0 0 9 19.4a1.65 1.65 0 0 0-1.82.33l-.06.06a2 2 0 0 1-2.83 0 2 2 0 0 1 0-2.83l.06-.06a1.65 1.65 0 0 0 .33-1.82 1.65 1.65 0 0 0-1.51-1H3a2 2 0 0 1-2-2 2 2 0 0 1 2-2h.09A1.65 1.65 0 0 0 4.6 9a1.65 1.65 0 0 0-.33-1.82l-.06-.06a2 2 0 0 1 0-2.83 2 2 0 0 1 2.83 0l.06.06a1.65 1.65 0 0 0 1.82.33H9a1.65 1.65 0 0 0 1-1.51V3a2 2 0 0 1 2-2 2 2 0 0 1 2 2v.09a1.65 1.65 0 0 0 1 1.51 1.65 1.65 0 0 0 1.82-.33l.06-.06a2 2 0 0 1 2.83 0 2 2 0 0 1 0 2.83l-.06.06a1.65 1.65 0 0 0-.33 1.82V9a1.65 1.65 0 0 0 1.51 1H21a2 2 0 0 1 2 2 2 2 0 0 1-2 2h-.09a1.65 1.65 0 0 0-1.51 1z"/></svg>;
        const BarChart = ({ className = "w-4 h-4" }) => <svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" className={className}><line x1="12" y1="20" x2="12" y2="10"/><line x1="18" y1="20" x2="18" y2="4"/><line x1="6" y1="20" x2="6" y2="16"/></svg>;
        const Moon = ({ className = "w-4 h-4" }) => <svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" className={className}><path d="M12 3a6 6 0 0 0 9 9 9 9 0 1 1-9-9Z"/></svg>;
        const Sun = ({ className = "w-4 h-4" }) => <svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" className={className}><circle cx="12" cy="12" r="4"/><path d="M12 2v2"/><path d="M12 20v2"/><path d="m4.93 4.93 1.41 1.41"/><path d="m17.66 17.66 1.41 1.41"/><path d="M2 12h2"/><path d="M20 12h2"/><path d="m6.34 17.66-1.41 1.41"/><path d="m19.07 4.93-1.41 1.41"/></svg>;
        const Eye = ({ className = "w-4 h-4" }) => <svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" className={className}><path d="M2 12s3-7 10-7 10 7 10 7-3 7-10 7-10-7-10-7Z"/><circle cx="12" cy="12" r="3"/></svg>;
        const Grid = ({ className = "w-4 h-4" }) => <svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" className={className}><rect x="3" y="3" width="7" height="7"/><rect x="14" y="3" width="7" height="7"/><rect x="14" y="14" width="7" height="7"/><rect x="3" y="14" width="7" height="7"/></svg>;
        const Flag = ({ className = "w-4 h-4" }) => <svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" className={className}><path d="M4 15s1-1 4-1 5 2 8 2 4-1 4-1V3s-1 1-4 1-5-2-8-2-4 1-4 1z"/><line x1="4" y1="22" x2="4" y2="15"/></svg>;
        const Shield = ({ className = "w-4 h-4" }) => <svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" className={className}><path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"/></svg>;
        const Globe = ({ className = "w-4 h-4" }) => <svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" className={className}><circle cx="12" cy="12" r="10"/><line x1="2" y1="12" x2="22" y2="12"/><path d="M12 2a15.3 15.3 0 0 1 4 10 15.3 15.3 0 0 1-4 10 15.3 15.3 0 0 1-4-10 15.3 15.3 0 0 1 4-10z"/></svg>;
        const Download = ({ className = "w-4 h-4" }) => <svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" className={className}><path d="M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4"/><polyline points="7 10 12 15 17 10"/><line x1="12" y1="15" x2="12" y2="3"/></svg>;
        const Upload = ({ className = "w-4 h-4" }) => <svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" className={className}><path d="M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4"/><polyline points="17 8 12 3 7 8"/><line x1="12" y1="3" x2="12" y2="15"/></svg>;
        const Key = ({ className = "w-4 h-4" }) => <svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" className={className}><circle cx="7.5" cy="15.5" r="5.5"/><path d="m21 2-9.6 9.6"/><path d="m15.5 7.5 3 3"/></svg>;
        const FileText = ({ className = "w-4 h-4" }) => <svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" className={className}><path d="M14.5 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V7.5L14.5 2z"/><polyline points="14 2 14 8 20 8"/></svg>;
        const Landmark = ({ className = "w-4 h-4" }) => <svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" className={className}><line x1="3" y1="22" x2="21" y2="22"/><line x1="6" y1="18" x2="6" y2="11"/><line x1="10" y1="18" x2="10" y2="11"/><line x1="14" y1="18" x2="14" y2="11"/><line x1="18" y1="18" x2="18" y2="11"/><polygon points="12 2 20 7 4 7 12 2"/></svg>;
        const Swords = ({ className = "w-4 h-4" }) => <svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" className={className}><polyline points="14.5 17.5 3 6 3 3 6 3 17.5 14.5"/><line x1="13" y1="19" x2="19" y2="13"/><line x1="16" y1="16" x2="20" y2="20"/><polyline points="9.5 6.5 21 18 21 21 18 21 6.5 9.5"/><line x1="11" y1="5" x2="5" y2="11"/><line x1="8" y1="8" x2="4" y2="4"/></svg>;
        const Coins = ({ className = "w-4 h-4" }) => <svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" className={className}><circle cx="8" cy="8" r="6"/><path d="M18 0a6 6 0 0 1 0 12"/><path d="M18 6a6 6 0 0 1 0 12"/><path d="M12 18a6 6 0 0 1-6-6"/></svg>;
        const RotateCw = ({ className = "w-4 h-4" }) => <svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" className={className}><path d="M21 12a9 9 0 1 1-9-9c2.52 0 4.93 1 6.74 2.74L21 8"/><path d="M21 3v5h-5"/></svg>;
        const Clock = ({ className = "w-4 h-4" }) => <svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" className={className}><circle cx="12" cy="12" r="10"/><polyline points="12 6 12 12 16 14"/></svg>;
        const QrCode = ({ className = "w-4 h-4" }) => <svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" className={className}><rect width="5" height="5" x="3" y="3" rx="1"/><rect width="5" height="5" x="16" y="3" rx="1"/><rect width="5" height="5" x="3" y="16" rx="1"/><path d="M21 16h-3a2 2 0 0 0-2 2v3"/><path d="M21 21v.01"/><path d="M12 7v3a2 2 0 0 1-2 2H7"/><path d="M3 12h.01"/><path d="M12 3h.01"/><path d="M12 16v.01"/><path d="M16 12h1"/><path d="M21 12v.01"/><path d="M12 21v-1"/></svg>;

        // 🛡️ SAFE STORAGE WRAPPER FOR GOOGLE SITES & SANDBOXED IFRAMES
        const safeStorage = {
            _mem: {},
            getItem(k) {
                try { return window.localStorage ? window.localStorage.getItem(k) : (this._mem[k] || null); }
                catch(e) { return this._mem[k] || null; }
            },
            setItem(k, v) {
                try { if (window.localStorage) window.localStorage.setItem(k, v); }
                catch(e) {}
                this._mem[k] = v;
            },
            removeItem(k) {
                try { if (window.localStorage) window.localStorage.removeItem(k); }
                catch(e) {}
                delete this._mem[k];
            }
        };

        function MasterQuizApp() {
            const [adminConfig, setAdminConfig] = useState(() => {
                try {
                    const saved = safeStorage.getItem('orla_admin_config');
                    return saved ? { ...DEFAULT_ADMIN_CONFIG, ...JSON.parse(saved) } : DEFAULT_ADMIN_CONFIG;
                } catch(e) {
                    return DEFAULT_ADMIN_CONFIG;
                }
            });

            const saveAdminConfig = (newCfg) => {
                setAdminConfig(newCfg);
                safeStorage.setItem('orla_admin_config', JSON.stringify(newCfg));
            };

            // 🌐 DYNAMIC APP CONFIG STATE (SUBJECT, EXAM TITLE, SCHOOL, MODULES)
            const [appConfigState, setAppConfigState] = useState(() => {
                try {
                    const saved = safeStorage.getItem('orla_active_app_config');
                    return saved ? { ...APP_CONFIG, ...JSON.parse(saved) } : APP_CONFIG;
                } catch(e) {
                    return APP_CONFIG;
                }
            });

            const saveAppConfigState = (newCfg) => {
                setAppConfigState(newCfg);
                safeStorage.setItem('orla_active_app_config', JSON.stringify(newCfg));
            };

            // 📦 DYNAMIC BANK SOAL WITH IMPORT/EXPORT PERSISTENCE
            const [currentBank, setCurrentBank] = useState(() => {
                try {
                    const saved = safeStorage.getItem('orla_custom_questions_bank');
                    const raw = saved ? JSON.parse(saved) : QUESTIONS_BANK;
                    return secureQuestionBank(raw);
                } catch(e) {
                    return secureQuestionBank(QUESTIONS_BANK);
                }
            });

            const [showWelcomeScreen, setShowWelcomeScreen] = useState(true);
            const [currentQIndex, setCurrentQIndex] = useState(0);
            const [selectedIndices, setSelectedIndices] = useState([]);
            const [score, setScore] = useState(0);
            const [quizFinished, setQuizFinished] = useState(false);
            const [isStarted, setIsStarted] = useState(false);
            const [shuffledQuestions, setShuffledQuestions] = useState(currentBank);
            const [isDarkMode, setIsDarkMode] = useState(false);
            const [isRemedialSession, setIsRemedialSession] = useState(false);

            // STATE NAVIGASI & RAGU-RAGU
            const [flaggedQuestions, setFlaggedQuestions] = useState({});
            const [showNavGridModal, setShowNavGridModal] = useState(false);
            const [showConfirmSubmitModal, setShowConfirmSubmitModal] = useState(false);

            const [showAdminModal, setShowAdminModal] = useState(false);
            const [adminInputPin, setAdminInputPin] = useState('');
            const [isAdminAuthenticated, setIsAdminAuthenticated] = useState(false);
            const [adminErrorMsg, setAdminErrorMsg] = useState('');
            const [showReviewModal, setShowReviewModal] = useState(false);
            const [newPinInput, setNewPinInput] = useState('');
            const [pinSuccessMsg, setPinSuccessMsg] = useState('');
            const [importStatusMsg, setImportStatusMsg] = useState('');

            const [studentName, setStudentName] = useState('');
            const [studentClass, setStudentClass] = useState('XII-1');
            const [examDate, setExamDate] = useState(() => new Date().toISOString().split('T')[0]);
            const [examToken, setExamToken] = useState('');
            const [formError, setFormError] = useState('');
            const [syncStatusMsg, setSyncStatusMsg] = useState('');

            const [adminActiveTab, setAdminActiveTab] = useState('monitoring');
            const [liveSessions, setLiveSessions] = useState({});

            const [switchCount, setSwitchCount] = useState(0);
            const [userAnswers, setUserAnswers] = useState({});
            const [toastMsg, setToastMsg] = useState('');

            const showToast = (msg) => {
                setToastMsg(msg);
                setTimeout(() => setToastMsg(''), 2500);
            };

            const handleExportLiveSessionsCSV = () => {
                const sessions = Object.values(liveSessions);
                if (sessions.length === 0) {
                    alert("Belum ada data siswa aktif yang terekam di sistem monitoring.");
                    return;
                }

                let csvContent = "data:text/csv;charset=utf-8,";
                csvContent += "No,Nama Siswa,Kelas,Status,Progress Soal,Terjawab,Ragu,Pindah Tab,Terakhir Aktif\n";

                sessions.forEach((s, idx) => {
                    const row = [
                        idx + 1,
                        `"${(s.nama || s.studentName || '-').replace(/"/g, '""')}"`,
                        `"${(s.kelas || s.studentClass || '-').replace(/"/g, '""')}"`,
                        `"${s.status || '-'}"`,
                        `"${s.currentQ || 0}/${s.totalQuestions || 50}"`,
                        s.totalAnswered || 0,
                        s.totalFlagged || 0,
                        s.switchCount || 0,
                        `"${s.lastActive || '-'}"`
                    ];
                    csvContent += row.join(",") + "\n";
                });

                const encodedUri = encodeURI(csvContent);
                const link = document.createElement("a");
                link.setAttribute("href", encodedUri);
                link.setAttribute("download", `Rekap_Live_Monitoring_Kelas_${new Date().toISOString().slice(0, 10)}.csv`);
                document.body.appendChild(link);
                link.click();
                link.remove();
            };

            const TOTAL_EXAM_TIME = (adminConfig.examDurationMinutes || 90) * 60;
            const [timeLeft, setTimeLeft] = useState(TOTAL_EXAM_TIME);

            // ANTI-INSPECT ELEMENT & BLOKIR KLIK KANAN
            useEffect(() => {
                if (!isStarted || quizFinished) return;

                const handleContextMenu = (e) => {
                    if (adminConfig.enableDisableRightClick) {
                        e.preventDefault();
                    }
                };

                const handleKeyDown = (e) => {
                    if (!adminConfig.enableDisableInspect) return;
                    if (
                        e.keyCode === 123 ||
                        (e.ctrlKey && e.shiftKey && (e.keyCode === 73 || e.keyCode === 74 || e.keyCode === 67)) ||
                        (e.ctrlKey && e.keyCode === 85)
                    ) {
                        e.preventDefault();
                    }
                };

                window.addEventListener('contextmenu', handleContextMenu);
                window.addEventListener('keydown', handleKeyDown);
                return () => {
                    window.removeEventListener('contextmenu', handleContextMenu);
                    window.removeEventListener('keydown', handleKeyDown);
                };
            }, [isStarted, quizFinished, adminConfig.enableDisableRightClick, adminConfig.enableDisableInspect]);

            useEffect(() => {
                if (!isStarted || quizFinished || !adminConfig.enableAntiCheat) return;
                const handleVisibility = () => {
                    if (document.hidden) {
                        setSwitchCount(prev => {
                            const updated = prev + 1;
                            pushLiveProgress({ switches: updated });
                            return updated;
                        });
                    }
                };
                const handleFullscreenChange = () => {
                    if (adminConfig.enableFullscreenMode && !document.fullscreenElement && !document.webkitFullscreenElement) {
                        showToast('⚠️ Anda keluar dari Mode Layar Penuh (Fullscreen)!');
                    }
                };

                document.addEventListener('visibilitychange', handleVisibility);
                document.addEventListener('fullscreenchange', handleFullscreenChange);
                document.addEventListener('webkitfullscreenchange', handleFullscreenChange);
                return () => {
                    document.removeEventListener('visibilitychange', handleVisibility);
                    document.removeEventListener('fullscreenchange', handleFullscreenChange);
                    document.removeEventListener('webkitfullscreenchange', handleFullscreenChange);
                };
            }, [isStarted, quizFinished, adminConfig.enableAntiCheat, adminConfig.enableFullscreenMode]);

            const refreshLiveMonitoringData = () => {
                try {
                    const stored = JSON.parse(safeStorage.getItem('cbt_live_monitoring_db') || '{}');
                    setLiveSessions(stored);
                } catch(e) {}
            };

            useEffect(() => {
                refreshLiveMonitoringData();
                const interval = setInterval(refreshLiveMonitoringData, 3000);
                return () => clearInterval(interval);
            }, []);

            const pushLiveProgress = (customData = {}) => {
                if (!studentName.trim()) return;
                const ansMap = customData.answers || userAnswers;
                const flagMap = customData.flags || flaggedQuestions;
                const curQ = customData.qIndex !== undefined ? customData.qIndex : currentQIndex;
                const curSwitches = customData.switches !== undefined ? customData.switches : switchCount;
                const curStatus = customData.status || (quizFinished ? 'SELESAI' : (isStarted ? 'MENGERJAKAN' : 'REGISTRASI'));

                const sessionPayload = {
                    id: `${studentClass}-${studentName.replace(/\s+/g, '_')}`,
                    nama: studentName,
                    kelas: studentClass,
                    currentQ: curQ + 1,
                    totalAnswered: Object.keys(ansMap).length,
                    totalFlagged: Object.values(flagMap).filter(Boolean).length,
                    totalQuestions: shuffledQuestions.length || currentBank.length || 50,
                    switchCount: curSwitches,
                    status: curStatus,
                    lastActive: new Date().toLocaleTimeString('id-ID'),
                    timestamp: Date.now(),
                    answers: ansMap
                };

                try {
                    const existing = JSON.parse(safeStorage.getItem('cbt_live_monitoring_db') || '{}');
                    existing[sessionPayload.id] = sessionPayload;
                    safeStorage.setItem('cbt_live_monitoring_db', JSON.stringify(existing));
                    setLiveSessions(prev => ({ ...prev, [sessionPayload.id]: sessionPayload }));
                } catch(e) {}

                if (adminConfig.googleWebhookUrl && adminConfig.googleWebhookUrl.trim() !== '') {
                    try {
                        fetch(adminConfig.googleWebhookUrl.trim(), {
                            method: 'POST',
                            mode: 'no-cors',
                            headers: { 'Content-Type': 'application/json' },
                            body: JSON.stringify({
                                type: 'LIVE_HEARTBEAT',
                                ...sessionPayload
                            })
                        }).catch(() => {});
                    } catch(e) {}
                }
            };

            useEffect(() => {
                let timer = null;
                if (isStarted && !quizFinished) {
                    timer = setInterval(() => {
                        setTimeLeft(prev => {
                            if (prev <= 1) { 
                                clearInterval(timer); 
                                setQuizFinished(true); 
                                return 0; 
                            }
                            return prev - 1;
                        });
                    }, 1000);
                }
                return () => { if (timer) clearInterval(timer); };
            }, [isStarted, quizFinished]);

            const finalScorePercentage = useMemo(() => {
                let totalCorrect = 0;
                Object.keys(userAnswers).forEach(idx => {
                    if (userAnswers[idx] && userAnswers[idx].isCorrect) totalCorrect += 1;
                });
                return Math.round((totalCorrect / (shuffledQuestions.length || 1)) * 100);
            }, [userAnswers, shuffledQuestions]);

            const isPassedKKM = finalScorePercentage >= adminConfig.passScore;

            // AUTO-SYNC NILAI KE GOOGLE SHEETS VIA WEBHOOK
            useEffect(() => {
                if (quizFinished) {
                    pushLiveProgress({ status: 'SELESAI' });
                }
                if (quizFinished && adminConfig.googleWebhookUrl && adminConfig.googleWebhookUrl.trim() !== '') {
                    setSyncStatusMsg('Mengirim data nilai ke Google Sheets...');
                    fetch(adminConfig.googleWebhookUrl.trim(), {
                        method: 'POST',
                        mode: 'no-cors',
                        headers: { 'Content-Type': 'application/json' },
                        body: JSON.stringify({
                            nama: studentName,
                            kelas: studentClass,
                            tanggal: examDate,
                            skor: finalScorePercentage,
                            status: isPassedKKM ? "LULUS KKM" : "PERLU REMIDIAL",
                            switchCount: switchCount,
                            mataPelajaran: APP_CONFIG.subjectName,
                            judulUjian: APP_CONFIG.examTitle
                        })
                    })
                    .then(() => setSyncStatusMsg('Data nilai berhasil tersimpan di Google Sheets Guru!'))
                    .catch(() => setSyncStatusMsg('Gagal terhubung ke Google Sheets (Cek URL Webhook).'));
                }
            }, [quizFinished]);

            const formatTime = (seconds) => {
                const m = Math.floor(seconds / 60);
                const s = seconds % 60;
                return `${m.toString().padStart(2, '0')}:${s.toString().padStart(2, '0')}`;
            };

            const formatDateIndonesian = (dateStr) => {
                if (!dateStr) return '';
                const dateObj = new Date(dateStr);
                if (isNaN(dateObj.getTime())) return dateStr;
                return dateObj.toLocaleDateString('id-ID', { day: 'numeric', month: 'long', year: 'numeric' });
            };

            const handleOptionClick = (index) => {
                const currentQ = shuffledQuestions[currentQIndex];
                if (adminConfig.enableMultiFormat && currentQ.type === 'multiple') {
                    if (selectedIndices.includes(index)) {
                        setSelectedIndices(selectedIndices.filter(i => i !== index));
                    } else {
                        setSelectedIndices([...selectedIndices, index].sort());
                    }
                } else {
                    setSelectedIndices([index]);
                }
            };

            const jumpToQuestion = (targetIndex) => {
                setCurrentQIndex(targetIndex);
                if (userAnswers[targetIndex] && userAnswers[targetIndex].selectedIndices) {
                    setSelectedIndices(userAnswers[targetIndex].selectedIndices);
                } else {
                    setSelectedIndices([]);
                }
                setShowNavGridModal(false);
            };

            const toggleFlagCurrentQuestion = () => {
                setFlaggedQuestions(prev => {
                    const updated = { ...prev, [currentQIndex]: !prev[currentQIndex] };
                    pushLiveProgress({ flags: updated });
                    return updated;
                });
            };

            const handleSaveAnswer = () => {
                if (selectedIndices.length === 0) return;
                const currentQ = shuffledQuestions[currentQIndex];
                const correctKeys = getCorrectKeys(currentQ);
                
                let isCorrect = false;
                if (currentQ.type === 'multiple') {
                    const correctSorted = [...correctKeys].sort().join(',');
                    const selectedSorted = [...selectedIndices].sort().join(',');
                    isCorrect = correctSorted === selectedSorted;
                } else {
                    isCorrect = selectedIndices.includes(correctKeys[0]);
                }

                const updatedAnswers = {
                    ...userAnswers,
                    [currentQIndex]: { selectedIndices: [...selectedIndices], isCorrect, questionId: currentQ.id }
                };
                setUserAnswers(updatedAnswers);
                showToast(`✓ Jawaban soal no. ${currentQIndex + 1} tersimpan!`);

                if (currentQIndex + 1 >= shuffledQuestions.length) {
                    pushLiveProgress({ answers: updatedAnswers, qIndex: currentQIndex });
                    setShowConfirmSubmitModal(true);
                } else {
                    const nextIdx = currentQIndex + 1;
                    setCurrentQIndex(nextIdx);
                    pushLiveProgress({ answers: updatedAnswers, qIndex: nextIdx });
                    if (updatedAnswers[nextIdx] && updatedAnswers[nextIdx].selectedIndices) {
                        setSelectedIndices(updatedAnswers[nextIdx].selectedIndices);
                    } else {
                        setSelectedIndices([]);
                    }
                }
            };

            const handleStartQuiz = (e) => {
                e.preventDefault();
                if (!studentName.trim()) { setFormError('Nama Lengkap Wajib Diisi.'); return; }
                if (examToken.trim().toLowerCase() !== adminConfig.requiredToken.toLowerCase()) {
                    setFormError(`Token Ujian Salah! Harap gunakan token resmi (${adminConfig.requiredToken}).`);
                    return;
                }
                setFormError('');

                const prepared = prepareShuffledQuestions(currentBank, adminConfig);
                setShuffledQuestions(prepared);

                if (adminConfig.enableFullscreenMode) {
                    try {
                        if (document.documentElement.requestFullscreen) {
                            document.documentElement.requestFullscreen().catch(() => {});
                        } else if (document.documentElement.webkitRequestFullscreen) {
                            document.documentElement.webkitRequestFullscreen().catch(() => {});
                        }
                    } catch(e) {}
                }

                setIsStarted(true);
                pushLiveProgress({ status: 'MENGERJAKAN', qIndex: 0, answers: {} });
            };

            const getPredicate = () => {
                if (finalScorePercentage >= 90) return { title: `Pakar ${appConfigState.subjectName} (Sangat Baik)`, desc: "Analisis konsep dan penguasaan materi Anda luar biasa!", color: "text-amber-700" };
                if (finalScorePercentage >= adminConfig.passScore) return { title: "Mahir (Lulus KKM)", desc: "Pemahaman konsep dan analisis Anda memenuhi standar KKM.", color: "text-blue-700" };
                if (finalScorePercentage >= 50) return { title: "Cukup Memahami", desc: "Pemahaman dasar cukup memadai, disarankan membaca kembali modul.", color: "text-emerald-700" };
                return { title: "Perlu Remedial", desc: "Mari mendalami kembali materi asesmen ini.", color: "text-rose-700" };
            };

            const getModuleMastery = () => {
                const activeModules = (appConfigState.modules && appConfigState.modules.length > 0) ? appConfigState.modules : APP_CONFIG.modules;
                return activeModules.map(mod => {
                    let total = 0, correct = 0;
                    shuffledQuestions.forEach((q, idx) => {
                        const mId = q.moduleId || questionModuleMap[q.id] || 1;
                        if (mId === mod.id) {
                            total += 1;
                            if (userAnswers[idx] && userAnswers[idx].isCorrect) correct += 1;
                        }
                    });
                    const percentage = total > 0 ? Math.round((correct / total) * 100) : 0;
                    let badge = { text: "Sangat Menguasai", bg: "bg-emerald-100 text-emerald-800 border-emerald-300" };
                    if (percentage < 60) badge = { text: "Perlu Pendalaman", bg: "bg-rose-100 text-rose-800 border-rose-300" };
                    else if (percentage < 80) badge = { text: "Cukup Baik", bg: "bg-amber-100 text-amber-800 border-amber-300" };

                    return { ...mod, total, correct, percentage, badge };
                });
            };

            const renderModuleIcon = (iconType) => {
                switch(iconType) {
                    case 'landmark': return <Landmark className="w-5 h-5 text-amber-400" />;
                    case 'swords': return <Swords className="w-5 h-5 text-amber-400" />;
                    case 'coins': return <Coins className="w-5 h-5 text-amber-400" />;
                    case 'rotate': return <RotateCw className="w-5 h-5 text-amber-400" />;
                    default: return <FileText className="w-5 h-5 text-amber-400" />;
                }
            };

            const startRemedialMode = () => {
                const wrongIds = Object.keys(userAnswers)
                    .filter(idx => !userAnswers[idx].isCorrect)
                    .map(idx => shuffledQuestions[idx].id);

                const remedialQuestionsBank = currentBank.filter(q => wrongIds.includes(q.id));
                if (remedialQuestionsBank.length === 0) return;

                setShuffledQuestions(remedialQuestionsBank);
                setCurrentQIndex(0);
                setScore(0);
                setUserAnswers({});
                setSelectedIndices([]);
                setFlaggedQuestions({});
                setQuizFinished(false);
                setIsRemedialSession(true);
                setTimeLeft(remedialQuestionsBank.length * 90);
            };

            const handleChangePin = (e) => {
                e.preventDefault();
                if (!newPinInput.trim()) return;
                saveAdminConfig({ ...adminConfig, adminPin: newPinInput.trim() });
                setPinSuccessMsg(`PIN Admin berhasil diubah menjadi: ${newPinInput.trim()}`);
                setNewPinInput('');
                setTimeout(() => setPinSuccessMsg(''), 4000);
            };

            const handleExportJSON = () => {
                const exportableBank = currentBank.map(q => {
                    const copy = { ...q, correctIndices: getCorrectKeys(q) };
                    delete copy._securedKey;
                    return copy;
                });
                const exportData = {
                    appConfig: appConfigState,
                    questionsBank: exportableBank,
                    version: "1.0",
                    exportedAt: new Date().toISOString()
                };
                const dataStr = "data:text/json;charset=utf-8," + encodeURIComponent(JSON.stringify(exportData, null, 2));
                const downloadAnchor = document.createElement('a');
                downloadAnchor.setAttribute("href", dataStr);
                downloadAnchor.setAttribute("download", `Bank_Soal_${appConfigState.subjectName.replace(/\s+/g, '_')}_${appConfigState.examTitle.replace(/\s+/g, '_')}.json`);
                document.body.appendChild(downloadAnchor);
                downloadAnchor.click();
                downloadAnchor.remove();
            };

            const handleExportResultJSON = () => {
                const resultPayload = {
                    studentName,
                    studentClass,
                    examDate,
                    score: finalScorePercentage,
                    isPassedKKM,
                    kkm: adminConfig.passScore,
                    switchCount,
                    totalAnswered: Object.keys(userAnswers).length,
                    totalQuestions: shuffledQuestions.length,
                    userAnswers,
                    exportedAt: new Date().toISOString()
                };
                const dataStr = "data:text/json;charset=utf-8," + encodeURIComponent(JSON.stringify(resultPayload, null, 2));
                const downloadAnchor = document.createElement('a');
                downloadAnchor.setAttribute("href", dataStr);
                downloadAnchor.setAttribute("download", `Hasil_Ujian_${studentName.replace(/\s+/g, '_')}_${studentClass}.json`);
                document.body.appendChild(downloadAnchor);
                downloadAnchor.click();
                downloadAnchor.remove();
            };

            const handleRestartExam = () => {
                if (confirm('Apakah Anda yakin ingin kembali ke halaman utama pendaftaran ujian? Sesi saat ini akan direset.')) {
                    setShowWelcomeScreen(true);
                    setIsStarted(false);
                    setQuizFinished(false);
                    setCurrentQIndex(0);
                    setUserAnswers({});
                    setSelectedIndices([]);
                    setFlaggedQuestions({});
                    setSwitchCount(0);
                    setTimeLeft((adminConfig.examDurationMinutes || 90) * 60);
                }
            };

            const handleImportJSON = (e) => {
                const file = e.target.files[0];
                if (!file) return;

                if (!confirm(`Apakah Anda yakin ingin meng-unggah dan mengganti bank soal aktif dengan file "${file.name}"?`)) {
                    e.target.value = '';
                    return;
                }

                const reader = new FileReader();
                reader.onload = (event) => {
                    try {
                        const parsed = JSON.parse(event.target.result);
                        let rawList = [];
                        if (Array.isArray(parsed)) {
                            rawList = parsed;
                        } else if (parsed.questionsBank && Array.isArray(parsed.questionsBank)) {
                            rawList = parsed.questionsBank;
                        } else {
                            setImportStatusMsg('Format JSON tidak valid. Gunakan array soal atau objek questionsBank.');
                            return;
                        }

                        if (rawList.length === 0) {
                            setImportStatusMsg('File JSON tidak berisi soal.');
                            return;
                        }

                        const isValid = rawList.every(q => (q.question || q.soal || q.pertanyaan) && (q.options || q.pilihan || q.jawaban || q.opsi));
                        if (!isValid) {
                            setImportStatusMsg('Format soal tidak sesuai: Setiap soal wajib memiliki pertanyaan dan opsi jawaban.');
                            return;
                        }

                        const normalizedList = rawList.map((q, idx) => {
                            const rawOpts = q.options || q.pilihan || q.jawaban || q.opsi || [];
                            const cleanOpts = rawOpts.map(opt => (typeof opt === 'object' && opt !== null && opt.text) ? opt.text : String(opt));
                            return {
                                id: q.id || idx + 1,
                                type: q.type || (q.kunci && Array.isArray(q.kunci) && q.kunci.length > 1 ? 'multiple' : 'single'),
                                category: q.category || q.kategori || q.topik || 'Materi',
                                moduleId: q.moduleId || q.modulId || 1,
                                scenario: q.scenario || q.stimulus || q.deskripsi || '',
                                question: q.question || q.soal || q.pertanyaan || 'Soal tanpa teks',
                                options: cleanOpts,
                                correctIndices: q.correctIndices || q.kunciIndices || (typeof q.kunci === 'number' ? [q.kunci] : Array.isArray(q.kunci) ? q.kunci : [0]),
                                explanation: q.explanation || q.pembahasan || q.alasan || 'Tidak ada penjelasan.'
                            };
                        });

                        const securedList = secureQuestionBank(normalizedList);
                        setCurrentBank(securedList);
                        setShuffledQuestions(securedList);
                        safeStorage.setItem('orla_custom_questions_bank', JSON.stringify(securedList));

                        if (parsed.appConfig) {
                            saveAppConfigState({ ...APP_CONFIG, ...parsed.appConfig });
                        }

                        setImportStatusMsg(`Berhasil meng-import ${normalizedList.length} soal baru (${parsed.appConfig ? parsed.appConfig.subjectName || 'Mapel Baru' : 'Mapel kustom'})!`);
                        setTimeout(() => setImportStatusMsg(''), 5000);
                    } catch(err) {
                        setImportStatusMsg('Gagal membaca file JSON. Pastikan format file valid.');
                    }
                };
                reader.readAsText(file);
                e.target.value = '';
            };

            const handleResetDefaultBank = () => {
                if (confirm('Apakah Anda yakin ingin mengembalikan bank soal ke versi default Sejarah Orde Lama?')) {
                    const secured = secureQuestionBank(QUESTIONS_BANK);
                    setCurrentBank(secured);
                    setShuffledQuestions(secured);
                    saveAppConfigState(APP_CONFIG);
                    safeStorage.removeItem('orla_custom_questions_bank'); 
                    safeStorage.removeItem('orla_active_app_config'); 
                    setImportStatusMsg('Bank soal berhasil dikembalikan ke default.');
                    setTimeout(() => setImportStatusMsg(''), 4000);
                }
            };

            const handleDirectPdfDownload = () => {
                const element = document.getElementById('printable-certificate');
                if (!element) return;
                const opt = {
                    margin: [5, 5, 5, 5],
                    filename: `Sertifikat_${APP_CONFIG.subjectName.replace(/\s+/g, '_')}_${studentName.replace(/\s+/g, '_')}.pdf`,
                    image: { type: 'jpeg', quality: 0.98 },
                    html2canvas: { scale: 2, useCORS: true },
                    jsPDF: { unit: 'mm', format: 'a4', orientation: 'landscape' }
                };
                if (window.html2pdf) window.html2pdf().set(opt).from(element).save();
                else window.print();
            };

            const handleGenerateRandomToken = () => {
                const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
                let rand = '';
                for (let i = 0; i < 6; i++) {
                    rand += chars.charAt(Math.floor(Math.random() * chars.length));
                }
                saveAdminConfig({ ...adminConfig, requiredToken: rand });
            };

            if (showWelcomeScreen) {
                return (
                    <div className="flex-grow flex flex-col items-center justify-center p-4 md:p-8 bg-gradient-to-br from-slate-950 via-amber-950 to-slate-950 min-h-screen text-slate-100 text-center relative overflow-hidden">
                        <div className="absolute top-4 right-4 z-20">
                            <button 
                                onClick={() => { setShowAdminModal(true); setIsAdminAuthenticated(false); setAdminInputPin(''); setAdminErrorMsg(''); }}
                                className="px-4 py-2 bg-slate-900/90 border border-amber-500/40 rounded-xl text-xs font-bold text-amber-300 flex items-center gap-2 shadow-lg cursor-pointer hover:bg-slate-800 transition-all"
                            >
                                <Settings className="w-4 h-4 text-amber-400" />
                                <span>Panel Admin Guru</span>
                            </button>
                        </div>

                        <div className="max-w-3xl w-full bg-slate-900/90 backdrop-blur-xl rounded-3xl border border-amber-500/30 p-6 md:p-10 shadow-2xl z-10 fade-in my-6">
                            <div className="inline-flex items-center gap-2 bg-amber-500/10 border border-amber-500/30 px-4 py-1.5 rounded-full mb-6">
                                <span className="w-2 h-2 rounded-full bg-amber-400 animate-ping inline-block"></span>
                                <span className="text-xs font-bold uppercase tracking-widest text-amber-300">
                                    {APP_CONFIG.subjectName} • {APP_CONFIG.gradeFase}
                                </span>
                            </div>

                            <h1 className="text-3xl md:text-5xl font-black text-white leading-tight mb-3 serif">
                                {APP_CONFIG.examTitle}
                            </h1>

                            <p className="max-w-xl mx-auto text-slate-300 text-sm md:text-base leading-relaxed mb-8 italic">
                                {APP_CONFIG.subtitle}
                            </p>

                            <div className="grid grid-cols-2 md:grid-cols-4 gap-3 mb-8 text-left text-xs">
                                <div className="p-3.5 bg-slate-800/80 rounded-2xl border border-slate-700">
                                    <div className="flex items-center gap-2 text-amber-400 font-bold text-lg mb-1">
                                        <FileText className="w-5 h-5 text-amber-400" />
                                        <span>{currentBank.length} Soal</span>
                                    </div>
                                    <h4 className="font-bold text-white">Bank Soal Active</h4>
                                    <p className="text-slate-400 text-[11px] mt-0.5">TKA HOTS Kemendikdasmen</p>
                                </div>
                                <div className="p-3.5 bg-slate-800/80 rounded-2xl border border-slate-700">
                                    <div className="flex items-center gap-2 text-amber-400 font-bold text-lg mb-1">
                                        <Grid className="w-5 h-5 text-amber-400" />
                                        <span>Navigasi CBT</span>
                                    </div>
                                    <h4 className="font-bold text-white">Grid &amp; Ragu-Ragu</h4>
                                    <p className="text-slate-400 text-[11px] mt-0.5">Lompat nomor &amp; penanda</p>
                                </div>
                                <div className="p-3.5 bg-slate-800/80 rounded-2xl border border-slate-700">
                                    <div className="flex items-center gap-2 text-amber-400 font-bold text-lg mb-1">
                                        <Shield className="w-5 h-5 text-amber-400" />
                                        <span>Anti-Cheat</span>
                                    </div>
                                    <h4 className="font-bold text-white">Security System</h4>
                                    <p className="text-slate-400 text-[11px] mt-0.5">Deteksi switch &amp; inspect</p>
                                </div>
                                <div className="p-3.5 bg-slate-800/80 rounded-2xl border border-slate-700">
                                    <div className="flex items-center gap-2 text-amber-400 font-bold text-lg mb-1">
                                        <Globe className="w-5 h-5 text-amber-400" />
                                        <span>Auto-Sync</span>
                                    </div>
                                    <h4 className="font-bold text-white">Google Sheets</h4>
                                    <p className="text-slate-400 text-[11px] mt-0.5">Webhook nilai otomatis</p>
                                </div>
                            </div>

                            <button 
                                onClick={() => setShowWelcomeScreen(false)}
                                className="w-full sm:w-auto px-10 py-4 bg-amber-600 hover:bg-amber-500 text-white font-extrabold text-lg rounded-2xl transition-all shadow-xl flex items-center justify-center gap-3 mx-auto cursor-pointer"
                            >
                                <span>Masuk ke Registrasi Ujian</span>
                                <ArrowRight className="w-5 h-5" />
                            </button>

                            <div className="mt-8 pt-6 border-t border-slate-800 flex justify-between items-center text-xs text-slate-500">
                                <span>{APP_CONFIG.schoolName}</span>
                                <span>KKM Kelulusan: <strong className="text-amber-300 font-bold">{adminConfig.passScore}</strong></span>
                            </div>
                        </div>

                        {/* PANEL ADMIN MODAL */}
                        {showAdminModal && (
                            <div className="fixed inset-0 bg-slate-950/90 backdrop-blur-md z-50 flex items-center justify-center p-4 text-left fade-in">
                                <div className="bg-slate-900 rounded-3xl max-w-2xl w-full p-6 shadow-2xl border-2 border-amber-500/50 text-slate-100 max-h-[90vh] overflow-y-auto custom-scroll">
                                    <div className="flex justify-between items-center pb-3 mb-4 border-b border-slate-800">
                                        <span className="font-bold text-amber-400 text-lg flex items-center gap-2">
                                            <Settings className="w-5 h-5" /> Panel Admin Guru
                                        </span>
                                        <button onClick={() => setShowAdminModal(false)} className="p-2 bg-slate-800 rounded-xl hover:bg-slate-700"><X className="w-5 h-5"/></button>
                                    </div>
                                    {!isAdminAuthenticated ? (
                                        <form onSubmit={(e) => { e.preventDefault(); if (adminInputPin === adminConfig.adminPin) setIsAdminAuthenticated(true); else setAdminErrorMsg('PIN Admin salah'); }} className="space-y-4 py-2">
                                            <p className="text-xs text-slate-300">Masukkan PIN Admin Guru:</p>
                                            <input type="password" required value={adminInputPin} onChange={(e) => setAdminInputPin(e.target.value)} placeholder="PIN Admin..." className="w-full p-3 bg-slate-800 border border-amber-500/40 rounded-xl text-center text-white font-mono text-lg" />
                                            {adminErrorMsg && <p className="text-xs text-rose-400 font-bold flex items-center justify-center gap-1"><X className="w-4 h-4" /> {adminErrorMsg}</p>}
                                            <button type="submit" className="w-full py-3 bg-amber-600 hover:bg-amber-500 font-bold rounded-xl text-white cursor-pointer transition-all">Buka Panel Admin</button>
                                        </form>
                                    ) : (
                                        <div className="space-y-4 text-xs">
                                            {/* TAB NAVIGATION ADMIN */}
                                            <div className="flex flex-wrap border-b border-slate-800 mb-4 gap-1">
                                                <button 
                                                    type="button" 
                                                    onClick={() => { setAdminActiveTab('monitoring'); refreshLiveMonitoringData(); }}
                                                    className={`pb-2.5 px-3 font-bold text-xs flex items-center gap-1.5 border-b-2 transition-all cursor-pointer relative ${adminActiveTab === 'monitoring' ? 'border-amber-400 text-amber-400' : 'border-transparent text-slate-400 hover:text-slate-200'}`}
                                                >
                                                    <BarChart className="w-4 h-4" /> Live Monitoring ({Object.keys(liveSessions).length})
                                                    <span className="w-2 h-2 rounded-full bg-emerald-400 animate-ping inline-block"></span>
                                                </button>
                                                <button 
                                                    type="button" 
                                                    onClick={() => setAdminActiveTab('params')}
                                                    className={`pb-2.5 px-3 font-bold text-xs flex items-center gap-1.5 border-b-2 transition-all cursor-pointer ${adminActiveTab === 'params' ? 'border-amber-400 text-amber-400' : 'border-transparent text-slate-400 hover:text-slate-200'}`}
                                                >
                                                    <Key className="w-4 h-4" /> Token &amp; Parameter
                                                </button>
                                                <button 
                                                    type="button" 
                                                    onClick={() => setAdminActiveTab('controls')}
                                                    className={`pb-2.5 px-3 font-bold text-xs flex items-center gap-1.5 border-b-2 transition-all cursor-pointer ${adminActiveTab === 'controls' ? 'border-amber-400 text-amber-400' : 'border-transparent text-slate-400 hover:text-slate-200'}`}
                                                >
                                                    <Settings className="w-4 h-4" /> Kontrol Panel Siswa
                                                </button>
                                                <button 
                                                    type="button" 
                                                    onClick={() => setAdminActiveTab('security')}
                                                    className={`pb-2.5 px-3 font-bold text-xs flex items-center gap-1.5 border-b-2 transition-all cursor-pointer ${adminActiveTab === 'security' ? 'border-amber-400 text-amber-400' : 'border-transparent text-slate-400 hover:text-slate-200'}`}
                                                >
                                                    <Shield className="w-4 h-4" /> Keamanan &amp; Sync
                                                </button>
                                            </div>

                                            {/* TAB 1: LIVE MONITORING */}
                                            {adminActiveTab === 'monitoring' && (
                                                <div className="space-y-4 fade-in">
                                                    {/* SUMMARY METRICS BAR */}
                                                    <div className="grid grid-cols-2 sm:grid-cols-4 gap-2">
                                                        <div className="p-3 bg-slate-800 rounded-xl border border-slate-700">
                                                            <p className="text-[10px] text-slate-400 font-bold uppercase">Total Siswa Active</p>
                                                            <p className="text-xl font-black text-white">{Object.keys(liveSessions).length}</p>
                                                        </div>
                                                        <div className="p-3 bg-slate-800 rounded-xl border border-emerald-500/40">
                                                            <p className="text-[10px] text-emerald-400 font-bold uppercase">Sedang Mengerjakan</p>
                                                            <p className="text-xl font-black text-emerald-400">
                                                                {Object.values(liveSessions).filter(s => s.status === 'MENGERJAKAN').length}
                                                            </p>
                                                        </div>
                                                        <div className="p-3 bg-slate-800 rounded-xl border border-rose-500/40">
                                                            <p className="text-[10px] text-rose-400 font-bold uppercase">Alert Switch Tab</p>
                                                            <p className="text-xl font-black text-rose-400">
                                                                {Object.values(liveSessions).filter(s => s.switchCount > 0).length}
                                                            </p>
                                                        </div>
                                                        <div className="p-3 bg-slate-800 rounded-xl border border-blue-500/40">
                                                            <p className="text-[10px] text-blue-400 font-bold uppercase">Sudah Selesai</p>
                                                            <p className="text-xl font-black text-blue-400">
                                                                {Object.values(liveSessions).filter(s => s.status === 'SELESAI').length}
                                                            </p>
                                                        </div>
                                                    </div>

                                                    {/* HEADER CONTROL */}
                                                    <div className="flex justify-between items-center pt-2">
                                                        <h4 className="font-bold text-amber-400 text-xs flex items-center gap-1.5">
                                                            <Eye className="w-4 h-4" /> Live Proctoring Status per Siswa
                                                        </h4>
                                                        <div className="flex gap-2">
                                                            <button 
                                                                type="button" 
                                                                onClick={handleExportLiveSessionsCSV} 
                                                                className="px-2.5 py-1 bg-amber-600 hover:bg-amber-500 text-white font-bold rounded-lg text-[11px] flex items-center gap-1 cursor-pointer transition-all shadow"
                                                            >
                                                                <Download className="w-3 h-3 text-white" /> Export CSV
                                                            </button>
                                                            <button 
                                                                type="button" 
                                                                onClick={refreshLiveMonitoringData} 
                                                                className="px-2.5 py-1 bg-indigo-700 hover:bg-indigo-600 text-white font-bold rounded-lg text-[11px] flex items-center gap-1 cursor-pointer transition-all"
                                                            >
                                                                <Refresh className="w-3 h-3" /> Refresh
                                                            </button>
                                                            <button 
                                                                type="button" 
                                                                onClick={() => { localStorage.removeItem('cbt_live_monitoring_db'); setLiveSessions({}); }} 
                                                                className="px-2.5 py-1 bg-slate-800 hover:bg-rose-950 text-rose-300 border border-slate-700 rounded-lg text-[11px] font-bold cursor-pointer transition-all"
                                                            >
                                                                Clear Data
                                                            </button>
                                                        </div>
                                                    </div>

                                                    {/* LIST SISWA CARDS */}
                                                    {Object.keys(liveSessions).length === 0 ? (
                                                        <div className="p-6 bg-slate-800/50 rounded-2xl border border-dashed border-slate-700 text-center text-slate-400 text-xs">
                                                            Belum ada data pengerjaan siswa. Sistem akan otomatis memantau siswa secara live saat mereka memulai ujian.
                                                        </div>
                                                    ) : (
                                                        <div className="grid grid-cols-1 sm:grid-cols-2 gap-2.5 max-h-[40vh] overflow-y-auto pr-1 custom-scroll">
                                                            {Object.values(liveSessions).map((sess, idx) => {
                                                                const progressPct = Math.round((sess.totalAnswered / (sess.totalQuestions || 50)) * 100);
                                                                const isWarning = sess.switchCount > 0;
                                                                const isDone = sess.status === 'SELESAI';
                                                                const isFlaggedHigh = sess.totalFlagged >= 3;

                                                                let cardBorder = "border-slate-700 bg-slate-800/80";
                                                                if (isDone) cardBorder = "border-blue-500/50 bg-blue-950/20";
                                                                else if (isWarning) cardBorder = "border-rose-500/60 bg-rose-950/30";
                                                                else if (isFlaggedHigh) cardBorder = "border-amber-500/50 bg-amber-950/20";

                                                                return (
                                                                    <div key={sess.id || idx} className={`p-3 rounded-2xl border ${cardBorder} shadow transition-all relative overflow-hidden`}>
                                                                        <div className="flex justify-between items-start mb-1.5">
                                                                            <div>
                                                                                <h5 className="font-extrabold text-white text-xs flex items-center gap-1.5">
                                                                                    <User className="w-3.5 h-3.5 text-amber-400" /> {sess.nama}
                                                                                </h5>
                                                                                <span className="text-[10px] text-slate-400 font-mono">{sess.kelas} • Last: {sess.lastActive}</span>
                                                                            </div>
                                                                            <span className={`text-[10px] font-bold px-2 py-0.5 rounded-full border uppercase ${
                                                                                isDone ? 'bg-blue-500/20 text-blue-300 border-blue-500/40' :
                                                                                isWarning ? 'bg-rose-500/20 text-rose-300 border-rose-500/40 animate-pulse' :
                                                                                isFlaggedHigh ? 'bg-amber-500/20 text-amber-300 border-amber-500/40' :
                                                                                'bg-emerald-500/20 text-emerald-300 border-emerald-500/40'
                                                                            }`}>
                                                                                {isDone ? 'Selesai' : (isWarning ? `ALERT: ${sess.switchCount}x Tab` : 'Mengerjakan')}
                                                                            </span>
                                                                        </div>

                                                                        <div className="space-y-1.5 mt-2">
                                                                            <div className="flex justify-between text-[11px] text-slate-300 font-bold">
                                                                                <span>📍 Soal No. {sess.currentQ}</span>
                                                                                <span>{sess.totalAnswered}/{sess.totalQuestions} Soal ({progressPct}%)</span>
                                                                            </div>
                                                                            <div className="w-full h-2 bg-slate-900 rounded-full overflow-hidden">
                                                                                <div 
                                                                                    className={`h-full transition-all duration-500 ${isDone ? 'bg-blue-500' : (isWarning ? 'bg-rose-500' : 'bg-amber-500')}`}
                                                                                    style={{ width: `${progressPct}%` }}
                                                                                ></div>
                                                                            </div>
                                                                            <div className="flex justify-between text-[10px] text-slate-400 pt-0.5">
                                                                                <span>🚩 Ragu-Ragu: <strong className="text-amber-400">{sess.totalFlagged}</strong></span>
                                                                                <span>🚨 Pindah Tab: <strong className={sess.switchCount > 0 ? "text-rose-400 font-black" : "text-slate-400"}>{sess.switchCount}x</strong></span>
                                                                            </div>
                                                                        </div>
                                                                    </div>
                                                                );
                                                            })}
                                                        </div>
                                                    )}
                                                </div>
                                            )}

                                            {/* TAB 2: PARAMETER UTAMA & TOKEN */}
                                            {adminActiveTab === 'params' && (
                                                <div className="space-y-4 fade-in">
                                                    <div className="p-4 bg-amber-500/10 border border-amber-500/40 rounded-2xl">
                                                        <div className="flex justify-between items-center mb-2">
                                                            <h4 className="font-bold text-amber-300 text-xs uppercase tracking-wider flex items-center gap-1.5">
                                                                <Key className="w-4 h-4 text-amber-400" /> Token Ujian Siswa Aktif
                                                            </h4>
                                                            <span className="text-[10px] text-amber-200/80 bg-amber-500/20 px-2 py-0.5 rounded-full font-semibold">Tersimpan Otomatis</span>
                                                        </div>
                                                        <div className="flex flex-col sm:flex-row gap-2 items-center">
                                                            <div className="relative w-full sm:w-auto flex-grow">
                                                                <input 
                                                                    type="text" 
                                                                    value={adminConfig.requiredToken} 
                                                                    onChange={(e) => saveAdminConfig({...adminConfig, requiredToken: e.target.value.toUpperCase()})} 
                                                                    placeholder="TOKEN UJIAN..." 
                                                                    className="w-full p-2.5 bg-slate-950 border border-amber-500/50 rounded-xl font-mono text-center font-black text-amber-300 text-lg uppercase tracking-widest" 
                                                                />
                                                            </div>
                                                            <button 
                                                                type="button"
                                                                onClick={handleGenerateRandomToken}
                                                                className="w-full sm:w-auto px-3.5 py-2.5 bg-amber-600 hover:bg-amber-500 text-white font-bold rounded-xl text-xs flex items-center justify-center gap-1.5 cursor-pointer shrink-0 transition-all shadow"
                                                            >
                                                                <Refresh className="w-4 h-4" />
                                                                <span>Acak Token Baru</span>
                                                            </button>
                                                        </div>
                                                        
                                                        {/* QR CODE GENERATOR */}
                                                        <div className="mt-3 p-4 bg-slate-900 border border-amber-500/30 rounded-2xl flex flex-col sm:flex-row items-center gap-4">
                                                            <div className="bg-white p-2 rounded-xl shadow-lg shrink-0">
                                                                <img 
                                                                    src={`https://api.qrserver.com/v1/create-qr-code/?size=120x120&data=${encodeURIComponent(adminConfig.requiredToken)}`} 
                                                                    alt="QR Token Ujian" 
                                                                    className="w-24 h-24 object-contain"
                                                                />
                                                            </div>
                                                            <div className="text-center sm:text-left space-y-1">
                                                                <h5 className="font-extrabold text-amber-400 text-xs uppercase tracking-wider flex items-center justify-center sm:justify-start gap-1.5">
                                                                    <QrCode className="w-4 h-4 text-amber-400" /> Proyektor QR Code Token Ujian
                                                                </h5>
                                                                <p className="text-slate-400 text-[11px] leading-relaxed">
                                                                    Tampilkan QR Code ini ke proyektor kelas agar siswa dapat memasukkan token <code className="text-amber-300 font-mono font-bold uppercase">{adminConfig.requiredToken}</code> secara otomatis.
                                                                </p>
                                                            </div>
                                                        </div>
                                                    </div>

                                                    <div className="grid grid-cols-2 gap-3">
                                                        <div className="p-3 bg-slate-800/80 rounded-xl border border-slate-700">
                                                            <label className="block text-slate-400 mb-1 font-bold">Durasi Ujian (Menit)</label>
                                                            <input type="number" min="5" max="300" value={adminConfig.examDurationMinutes} onChange={(e) => saveAdminConfig({...adminConfig, examDurationMinutes: parseInt(e.target.value) || 90})} className="w-full p-2 bg-slate-950 border border-slate-700 rounded-xl font-bold text-white text-center" />
                                                        </div>
                                                        <div className="p-3 bg-slate-800/80 rounded-xl border border-slate-700">
                                                            <label className="block text-slate-400 mb-1 font-bold">KKM Kelulusan (%)</label>
                                                            <input type="number" min="0" max="100" value={adminConfig.passScore} onChange={(e) => saveAdminConfig({...adminConfig, passScore: parseInt(e.target.value) || 75})} className="w-full p-2 bg-slate-950 border border-slate-700 rounded-xl font-bold text-amber-300 text-center" />
                                                        </div>
                                                    </div>

                                                    <div className="pt-2 border-t border-slate-800">
                                                        <h4 className="font-bold text-amber-400 mb-2 flex items-center gap-2">
                                                            <Key className="w-4 h-4" /> Ubah PIN Admin Guru
                                                        </h4>
                                                         <form onSubmit={handleChangePin} className="flex gap-2">
                                                            <input type="password" required value={newPinInput} onChange={(e) => setNewPinInput(e.target.value)} placeholder="PIN Rahasia Baru..." className="flex-grow p-2.5 bg-slate-800 border border-slate-700 rounded-xl font-mono text-white text-xs" />
                                                            <button type="submit" className="px-4 py-2.5 bg-amber-600 hover:bg-amber-500 font-bold rounded-xl text-white shrink-0 cursor-pointer transition-all text-xs">Simpan PIN</button>
                                                        </form>
                                                        {pinSuccessMsg && <p className="text-xs text-emerald-400 font-bold mt-1.5">{pinSuccessMsg}</p>}
                                                    </div>

                                                    {/* KELOLA METADATA MATA PELAJARAN & SEKOLAH */}
                                                    <div className="pt-2 border-t border-slate-800">
                                                        <h4 className="font-bold text-amber-400 mb-2 flex items-center gap-2">
                                                            <FileText className="w-4 h-4" /> Informasi &amp; Identitas Mata Pelajaran
                                                        </h4>
                                                        <div className="grid grid-cols-1 sm:grid-cols-2 gap-2">
                                                            <div>
                                                                <label className="block text-slate-400 text-[10px] mb-1 font-bold">Judul Asesmen / Ujian</label>
                                                                <input type="text" value={appConfigState.examTitle || ''} onChange={(e) => saveAppConfigState({...appConfigState, examTitle: e.target.value})} className="w-full p-2 bg-slate-800 border border-slate-700 rounded-xl text-xs text-white font-medium" />
                                                            </div>
                                                            <div>
                                                                <label className="block text-slate-400 text-[10px] mb-1 font-bold">Nama Mata Pelajaran</label>
                                                                <input type="text" value={appConfigState.subjectName || ''} onChange={(e) => saveAppConfigState({...appConfigState, subjectName: e.target.value})} className="w-full p-2 bg-slate-800 border border-slate-700 rounded-xl text-xs text-amber-300 font-bold" />
                                                            </div>
                                                            <div>
                                                                <label className="block text-slate-400 text-[10px] mb-1 font-bold">Nama Sekolah / Instansi</label>
                                                                <input type="text" value={appConfigState.schoolName || ''} onChange={(e) => saveAppConfigState({...appConfigState, schoolName: e.target.value})} className="w-full p-2 bg-slate-800 border border-slate-700 rounded-xl text-xs text-white" />
                                                            </div>
                                                            <div>
                                                                <label className="block text-slate-400 text-[10px] mb-1 font-bold">Nama Guru / Tim Penguji</label>
                                                                <input type="text" value={appConfigState.teacherName || ''} onChange={(e) => saveAppConfigState({...appConfigState, teacherName: e.target.value})} className="w-full p-2 bg-slate-800 border border-slate-700 rounded-xl text-xs text-white" />
                                                            </div>
                                                        </div>
                                                    </div>
                                                </div>
                                            )}

                                            {/* TAB 3: KONTROL PANEL SISWA */}
                                            {adminActiveTab === 'controls' && (
                                                <div className="space-y-3 fade-in">
                                                    <h4 className="font-bold text-amber-400 border-b border-slate-800 pb-2 flex items-center gap-2">
                                                        <Settings className="w-4 h-4" /> Pengatur &amp; Pengelola Tampilan Siswa
                                                    </h4>

                                                    <label className="flex justify-between items-center p-3 bg-slate-800 rounded-xl cursor-pointer hover:bg-slate-750">
                                                        <div>
                                                            <span className="font-bold block text-slate-200">1. Tampilkan Nilai Langsung Saat Selesai</span>
                                                            <span className="text-[10px] text-slate-400">Siswa dapat langsung melihat skor akhir begitu menekan tombol Selesai Ujian.</span>
                                                        </div>
                                                        <input type="checkbox" checked={adminConfig.enableShowScoreImmediately} onChange={(e) => saveAdminConfig({...adminConfig, enableShowScoreImmediately: e.target.checked})} className="w-4 h-4 accent-amber-500 shrink-0 ml-2" />
                                                    </label>

                                                    <label className="flex justify-between items-center p-3 bg-slate-800 rounded-xl cursor-pointer hover:bg-slate-750">
                                                        <div>
                                                            <span className="font-bold block text-slate-200">2. Izinkan Unduh Sertifikat Kelulusan PDF</span>
                                                            <span className="text-[10px] text-slate-400">Siswa yang lulus KKM dapat mengunduh sertifikat resmi berformat PDF.</span>
                                                        </div>
                                                        <input type="checkbox" checked={adminConfig.enableShowCertificate} onChange={(e) => saveAdminConfig({...adminConfig, enableShowCertificate: e.target.checked})} className="w-4 h-4 accent-amber-500 shrink-0 ml-2" />
                                                    </label>

                                                    <label className="flex justify-between items-center p-3 bg-slate-800 rounded-xl cursor-pointer hover:bg-slate-750">
                                                        <div>
                                                            <span className="font-bold block text-slate-200">3. Izinkan Fitur Penanda Ragu-Ragu</span>
                                                            <span className="text-[10px] text-slate-400">Menampilkan tombol Ragu-Ragu di lembar pengerjaan siswa.</span>
                                                        </div>
                                                        <input type="checkbox" checked={adminConfig.enableFlagQuestion} onChange={(e) => saveAdminConfig({...adminConfig, enableFlagQuestion: e.target.checked})} className="w-4 h-4 accent-amber-500 shrink-0 ml-2" />
                                                    </label>

                                                    <label className="flex justify-between items-center p-3 bg-slate-800 rounded-xl cursor-pointer hover:bg-slate-750">
                                                        <div>
                                                            <span className="font-bold block text-slate-200">4. Acak Urutan Soal (Shuffle Questions)</span>
                                                            <span className="text-[10px] text-slate-400">Mengacak susunan nomor soal untuk setiap siswa.</span>
                                                        </div>
                                                        <input type="checkbox" checked={adminConfig.enableShuffleQuestions} onChange={(e) => saveAdminConfig({...adminConfig, enableShuffleQuestions: e.target.checked})} className="w-4 h-4 accent-amber-500 shrink-0 ml-2" />
                                                    </label>

                                                    <label className="flex justify-between items-center p-3 bg-slate-800 rounded-xl cursor-pointer hover:bg-slate-750">
                                                        <div>
                                                            <span className="font-bold block text-slate-200">5. Acak Urutan Opsi Jawaban (Shuffle Options)</span>
                                                            <span className="text-[10px] text-slate-400">Mengacak urutan pilihan A, B, C, D, E per nomor.</span>
                                                        </div>
                                                        <input type="checkbox" checked={adminConfig.enableShuffleOptions} onChange={(e) => saveAdminConfig({...adminConfig, enableShuffleOptions: e.target.checked})} className="w-4 h-4 accent-amber-500 shrink-0 ml-2" />
                                                    </label>

                                                    <label className="flex justify-between items-center p-3 bg-slate-800 rounded-xl cursor-pointer hover:bg-slate-750">
                                                        <div>
                                                            <span className="font-bold block text-slate-200">6. Mode Review Jawaban &amp; Pembahasan</span>
                                                            <span className="text-[10px] text-slate-400">Izinkan siswa membaca pembahasan soal setelah ujian berakhir.</span>
                                                        </div>
                                                        <input type="checkbox" checked={adminConfig.enableReviewAnswers} onChange={(e) => saveAdminConfig({...adminConfig, enableReviewAnswers: e.target.checked})} className="w-4 h-4 accent-amber-500 shrink-0 ml-2" />
                                                    </label>

                                                    <label className="flex justify-between items-center p-3 bg-slate-800 rounded-xl cursor-pointer hover:bg-slate-750">
                                                        <div>
                                                            <span className="font-bold block text-slate-200">7. Mode Remedial (Soal Salah Only)</span>
                                                            <span className="text-[10px] text-slate-400">Memberikan sesi latihan ulangan bagi siswa yang belum tuntas KKM.</span>
                                                        </div>
                                                        <input type="checkbox" checked={adminConfig.enableRemedialMode} onChange={(e) => saveAdminConfig({...adminConfig, enableRemedialMode: e.target.checked})} className="w-4 h-4 accent-amber-500 shrink-0 ml-2" />
                                                    </label>

                                                    <label className="flex justify-between items-center p-3 bg-slate-800 rounded-xl cursor-pointer hover:bg-slate-750">
                                                        <div>
                                                            <span className="font-bold block text-slate-200">8. Toggle Dark / Light Mode Siswa</span>
                                                            <span className="text-[10px] text-slate-400">Menampilkan tombol pengubah tema gelap/terang bagi siswa.</span>
                                                        </div>
                                                        <input type="checkbox" checked={adminConfig.enableThemeToggle} onChange={(e) => saveAdminConfig({...adminConfig, enableThemeToggle: e.target.checked})} className="w-4 h-4 accent-amber-500 shrink-0 ml-2" />
                                                    </label>
                                                </div>
                                            )}

                                            {/* TAB 4: KEAMANAN & SYNC */}
                                            {adminActiveTab === 'security' && (
                                                <div className="space-y-4 fade-in">
                                                    <div className="pt-1">
                                                        <h4 className="font-bold text-amber-400 mb-2 flex items-center gap-2">
                                                            <Shield className="w-4 h-4" /> Keamanan &amp; Anti-Cheat Pure Web
                                                        </h4>
                                                        <label className="flex justify-between items-center p-3 bg-slate-800 rounded-xl cursor-pointer mb-2 hover:bg-slate-750">
                                                            <div>
                                                                <span className="font-bold block text-slate-200">Deteksi Switch Tab (Pencatat Pindah Layar)</span>
                                                                <span className="text-[10px] text-slate-400">Mencatat berapa kali siswa membuka Google/WhatsApp secara live.</span>
                                                            </div>
                                                            <input type="checkbox" checked={adminConfig.enableAntiCheat} onChange={(e) => saveAdminConfig({...adminConfig, enableAntiCheat: e.target.checked})} className="w-4 h-4 accent-amber-500 shrink-0 ml-2" />
                                                        </label>

                                                        <label className="flex justify-between items-center p-3 bg-slate-800 rounded-xl cursor-pointer mb-2 hover:bg-slate-750">
                                                            <div>
                                                                <span className="font-bold block text-slate-200">Wajibkan Mode Layar Penuh (Fullscreen Auto-Lock)</span>
                                                                <span className="text-[10px] text-slate-400">Mengunci browser dalam mode fullscreen saat ujian dimulai.</span>
                                                            </div>
                                                            <input type="checkbox" checked={adminConfig.enableFullscreenMode} onChange={(e) => saveAdminConfig({...adminConfig, enableFullscreenMode: e.target.checked})} className="w-4 h-4 accent-amber-500 shrink-0 ml-2" />
                                                        </label>

                                                        <label className="flex justify-between items-center p-3 bg-slate-800 rounded-xl cursor-pointer mb-2 hover:bg-slate-750">
                                                            <div>
                                                                <span className="font-bold block text-slate-200">Blokir Klik Kanan (Disable Right-Click)</span>
                                                                <span className="text-[10px] text-slate-400">Mencegah siswa membuka menu klik kanan.</span>
                                                            </div>
                                                            <input type="checkbox" checked={adminConfig.enableDisableRightClick} onChange={(e) => saveAdminConfig({...adminConfig, enableDisableRightClick: e.target.checked})} className="w-4 h-4 accent-amber-500 shrink-0 ml-2" />
                                                        </label>

                                                        <label className="flex justify-between items-center p-3 bg-slate-800 rounded-xl cursor-pointer mb-2 hover:bg-slate-750">
                                                            <div>
                                                                <span className="font-bold block text-slate-200">Blokir Inspect Element (F12, Ctrl+Shift+I)</span>
                                                                <span className="text-[10px] text-slate-400">Mematikan shortcut tombol inspeksi developer.</span>
                                                            </div>
                                                            <input type="checkbox" checked={adminConfig.enableDisableInspect} onChange={(e) => saveAdminConfig({...adminConfig, enableDisableInspect: e.target.checked})} className="w-4 h-4 accent-amber-500 shrink-0 ml-2" />
                                                        </label>

                                                        <label className="flex justify-between items-center p-3 bg-slate-800 rounded-xl cursor-pointer hover:bg-slate-750">
                                                            <div>
                                                                <span className="font-bold block text-slate-200">Proteksi Seleksi Teks (Anti Copy-Paste)</span>
                                                                <span className="text-[10px] text-slate-400">Memasang kelas select-none agar teks soal tidak bisa di-copy.</span>
                                                            </div>
                                                            <input type="checkbox" checked={adminConfig.enableDisableSelection} onChange={(e) => saveAdminConfig({...adminConfig, enableDisableSelection: e.target.checked})} className="w-4 h-4 accent-amber-500 shrink-0 ml-2" />
                                                        </label>
                                                    </div>

                                                    {/* FITUR IMPORT / EXPORT JSON BANK SOAL */}
                                                    <div className="pt-2 border-t border-slate-800">
                                                        <h4 className="font-bold text-amber-400 mb-1 flex items-center gap-2">
                                                            <FileText className="w-4 h-4" /> Kelola Bank Soal (JSON Import / Export)
                                                        </h4>
                                                        <p className="text-slate-400 text-[11px] mb-3">Unduh cadangan soal atau unggah file JSON soal materi lain (otomatis dikonversi).</p>
                                                        
                                                        <div className="grid grid-cols-1 sm:grid-cols-2 gap-2 mb-2">
                                                            <button onClick={handleExportJSON} type="button" className="w-full p-2.5 bg-indigo-700 hover:bg-indigo-600 text-white font-bold rounded-xl flex items-center justify-center gap-2 text-xs cursor-pointer transition-all">
                                                                <Download className="w-4 h-4" />
                                                                <span>Unduh (Export) JSON Soal</span>
                                                            </button>

                                                            <label className="w-full p-2.5 bg-emerald-700 hover:bg-emerald-600 text-white font-bold rounded-xl flex items-center justify-center gap-2 text-xs cursor-pointer text-center transition-all">
                                                                <Upload className="w-4 h-4" />
                                                                <span>Unggah (Import) JSON Soal</span>
                                                                <input type="file" accept=".json" onChange={handleImportJSON} className="hidden" />
                                                            </label>
                                                        </div>

                                                        <button onClick={handleResetDefaultBank} type="button" className="w-full p-2 bg-slate-800 hover:bg-slate-700 text-slate-300 rounded-xl text-[11px] font-medium border border-slate-700 cursor-pointer flex items-center justify-center gap-1.5">
                                                            <Refresh className="w-3.5 h-3.5" />
                                                            <span>Reset Kembali ke Bank Soal Default (Orde Lama)</span>
                                                        </button>

                                                        {importStatusMsg && <p className="text-xs font-bold mt-2 p-2 rounded-lg bg-slate-800 text-amber-300">{importStatusMsg}</p>}
                                                    </div>

                                                    {/* AUTO-SYNC GOOGLE SHEETS WEBHOOK */}
                                                    <div className="pt-2 border-t border-slate-800">
                                                        <h4 className="font-bold text-amber-400 mb-1 flex items-center gap-2">
                                                            <Globe className="w-4 h-4" /> Auto-Sync Nilai ke Google Sheets
                                                        </h4>
                                                        <label className="block text-slate-400 mb-1">URL Webhook Google Apps Script (Opsional)</label>
                                                        <input type="url" value={adminConfig.googleWebhookUrl || ''} onChange={(e) => saveAdminConfig({...adminConfig, googleWebhookUrl: e.target.value})} placeholder="https://script.google.com/macros/s/.../exec" className="w-full p-2.5 bg-slate-800 border border-slate-700 rounded-xl font-mono text-xs text-amber-300" />
                                                    </div>
                                                </div>
                                            )}

                                            <button onClick={() => setShowAdminModal(false)} className="w-full mt-4 py-3 bg-emerald-600 hover:bg-emerald-500 font-bold rounded-xl text-white text-sm cursor-pointer transition-all">Simpan &amp; Tutup Panel Admin</button>
                                        </div>
                                    )}
                                </div>
                            </div>
                        )}
                    </div>
                );
            }

            if (!isStarted) {
                const activeModules = (appConfigState.modules && appConfigState.modules.length > 0) ? appConfigState.modules : APP_CONFIG.modules;
                return (
                    <div className="flex-grow flex flex-col items-center justify-center p-4 md:p-6 bg-gradient-to-br from-amber-50 via-orange-50 to-amber-100 min-h-screen relative">
                        {/* FLOATING ADMIN BUTTON */}
                        <div className="absolute top-4 right-4 z-20">
                            <button 
                                onClick={() => { setShowAdminModal(true); setIsAdminAuthenticated(false); setAdminInputPin(''); setAdminErrorMsg(''); }}
                                className="px-4 py-2.5 bg-slate-900/90 backdrop-blur-md border border-amber-500/40 rounded-2xl text-xs font-bold text-amber-300 flex items-center gap-2 shadow-xl cursor-pointer hover:bg-slate-800 hover:scale-105 transition-all"
                            >
                                <Settings className="w-4 h-4 text-amber-400 animate-spin-slow" />
                                <span>Panel Admin Guru</span>
                            </button>
                        </div>

                        {/* MAIN LANDING CARD */}
                        <div className="max-w-2xl w-full bg-white rounded-3xl shadow-2xl overflow-hidden border border-amber-200/80 fade-in my-6">
                            {/* HERO HEADER */}
                            <div className="bg-slate-900 p-6 md:p-8 text-white text-center relative overflow-hidden">
                                <div className="absolute -top-12 -right-12 w-32 h-32 bg-amber-500/20 rounded-full blur-2xl"></div>
                                <div className="absolute -bottom-12 -left-12 w-32 h-32 bg-indigo-500/20 rounded-full blur-2xl"></div>
                                
                                <div className="inline-flex items-center gap-2 px-3 py-1 rounded-full bg-amber-500/20 border border-amber-500/40 text-amber-300 text-[11px] font-extrabold uppercase tracking-wider mb-3">
                                    <Award className="w-3.5 h-3.5" />
                                    <span>{appConfigState.gradeFase || 'Fase F'} • {appConfigState.schoolName}</span>
                                </div>

                                <h1 className="text-2xl md:text-3xl font-extrabold text-white tracking-tight serif mb-2">
                                    {appConfigState.examTitle}
                                </h1>
                                <p className="text-xs md:text-sm text-slate-300 max-w-lg mx-auto leading-relaxed">
                                    {appConfigState.subtitle || `Mata Pelajaran ${appConfigState.subjectName}`}
                                </p>

                                {/* METRICS PILLS */}
                                <div className="flex flex-wrap justify-center gap-2 mt-5 text-[11px] font-bold">
                                    <span className="px-3 py-1 rounded-full bg-slate-800 border border-slate-700 text-amber-300 flex items-center gap-1.5">
                                        <Clock className="w-3.5 h-3.5 text-amber-400" /> {adminConfig.examDurationMinutes || 90} Menit
                                    </span>
                                    <span className="px-3 py-1 rounded-full bg-slate-800 border border-slate-700 text-emerald-300 flex items-center gap-1.5">
                                        <Check className="w-3.5 h-3.5 text-emerald-400" /> KKM: {adminConfig.passScore}%
                                    </span>
                                    <span className="px-3 py-1 rounded-full bg-slate-800 border border-slate-700 text-indigo-300 flex items-center gap-1.5">
                                        <FileText className="w-3.5 h-3.5 text-indigo-400" /> {shuffledQuestions.length} Soal HOTS
                                    </span>
                                    {adminConfig.enableAntiCheat && (
                                        <span className="px-3 py-1 rounded-full bg-rose-950/80 border border-rose-500/50 text-rose-300 flex items-center gap-1.5">
                                            <Shield className="w-3.5 h-3.5 text-rose-400" /> Anti-Cheat Active
                                        </span>
                                    )}
                                </div>
                            </div>

                            {/* BODY CONTENT & FORM */}
                            <div className="p-6 md:p-8 space-y-6">
                                {/* CAKUPAN MODUL PREVIEW */}
                                <div>
                                    <h4 className="text-xs font-black uppercase text-slate-400 tracking-wider mb-2.5 flex items-center gap-1.5">
                                        <BookOpen className="w-4 h-4 text-amber-600" /> Cakupan Materi &amp; Modul Asesmen
                                    </h4>
                                    <div className="grid grid-cols-1 sm:grid-cols-2 gap-2">
                                        {activeModules.map((mod, idx) => (
                                            <div key={mod.id || idx} className="p-2.5 rounded-2xl bg-amber-50/60 border border-amber-200/80 flex items-center gap-2.5">
                                                <div className={`p-2 rounded-xl bg-gradient-to-br ${mod.gradient || 'from-amber-500 to-amber-700'} text-white shrink-0 shadow-sm`}>
                                                    {renderModuleIcon(mod.iconType)}
                                                </div>
                                                <div className="overflow-hidden">
                                                    <h5 className="font-bold text-slate-900 text-xs truncate">{mod.title}</h5>
                                                    <p className="text-[10px] text-slate-500 truncate">{mod.subtitle || 'Modul Asesmen'}</p>
                                                </div>
                                            </div>
                                        ))}
                                    </div>
                                </div>

                                {/* REGISTRATION FORM */}
                                <form onSubmit={handleStartQuiz} className="bg-slate-50 rounded-2xl p-5 border border-slate-200/80 space-y-4">
                                    <h4 className="text-xs font-black uppercase text-slate-700 tracking-wider flex items-center gap-1.5">
                                        <User className="w-4 h-4 text-amber-600" /> Lembar Registrasi Siswa
                                    </h4>

                                    <div>
                                        <label className="block text-xs font-bold text-slate-700 mb-1">Nama Lengkap Siswa *</label>
                                        <input 
                                            type="text" 
                                            required 
                                            value={studentName} 
                                            onChange={(e) => { setStudentName(e.target.value); setFormError(''); }} 
                                            placeholder="Ketik nama lengkap sesuai absensi..." 
                                            className="w-full p-3 rounded-xl border border-slate-300 text-sm font-medium bg-white focus:ring-2 focus:ring-amber-500 focus:border-amber-500 transition-all outline-none" 
                                        />
                                    </div>

                                    <div className="grid grid-cols-1 sm:grid-cols-3 gap-3">
                                        <div>
                                            <label className="block text-xs font-bold text-slate-700 mb-1">Kelas *</label>
                                            <select 
                                                value={studentClass} 
                                                onChange={(e) => setStudentClass(e.target.value)} 
                                                className="w-full p-3 rounded-xl border border-slate-300 text-sm font-medium bg-white focus:ring-2 focus:ring-amber-500 outline-none"
                                            >
                                                <option value="XII-1">XII-1</option>
                                                <option value="XII-2">XII-2</option>
                                                <option value="XII-3">XII-3</option>
                                                <option value="XII-4">XII-4</option>
                                                <option value="Fase F">Fase F</option>
                                            </select>
                                        </div>
                                        <div>
                                            <label className="block text-xs font-bold text-slate-700 mb-1">Tanggal *</label>
                                            <input 
                                                type="date" 
                                                required 
                                                value={examDate} 
                                                onChange={(e) => setExamDate(e.target.value)} 
                                                className="w-full p-3 rounded-xl border border-slate-300 text-sm font-medium bg-white focus:ring-2 focus:ring-amber-500 outline-none" 
                                            />
                                        </div>
                                        <div>
                                            <label className="block text-xs font-bold text-slate-700 mb-1">Token Ujian *</label>
                                            <input 
                                                type="text" 
                                                required 
                                                value={examToken} 
                                                onChange={(e) => { setExamToken(e.target.value); setFormError(''); }} 
                                                placeholder={`Token...`} 
                                                className="w-full p-3 rounded-xl border border-slate-300 text-sm font-mono font-bold uppercase text-amber-700 bg-white focus:ring-2 focus:ring-amber-500 outline-none" 
                                            />
                                        </div>
                                    </div>

                                    {formError && (
                                        <p className="text-xs text-rose-700 font-bold p-3 bg-rose-50 border border-rose-200 rounded-xl flex items-center gap-1.5 animate-shake">
                                            <X className="w-4 h-4 text-rose-600" /> {formError}
                                        </p>
                                    )}

                                    <button 
                                        type="submit" 
                                        className="w-full py-3.5 bg-gradient-to-r from-amber-600 to-amber-700 hover:from-amber-500 hover:to-amber-600 text-white font-extrabold rounded-xl transition-all shadow-lg hover:shadow-xl flex items-center justify-center gap-2 cursor-pointer text-sm tracking-wide"
                                    >
                                        <span>Mulai Asesmen {appConfigState.subjectName}</span>
                                        <ArrowRight className="w-4 h-4" />
                                    </button>
                                </form>
                            </div>
                        </div>
                    </div>
                );
            }

            if (quizFinished) {
                const predikat = getPredicate();
                const moduleMastery = getModuleMastery();

                return (
                    <div className="flex-grow p-4 md:p-8 bg-amber-50 min-h-screen">
                        <div className="max-w-4xl mx-auto space-y-6 fade-in">
                            <div className="bg-white rounded-3xl shadow-xl overflow-hidden text-center border-t-4 border-amber-600">
                                <div className="bg-slate-900 p-6 text-white">
                                    <h2 className="text-2xl font-bold serif">Hasil Asesmen Interaktif</h2>
                                    <p className="opacity-80 text-xs mt-1">Siswa: {studentName} ({studentClass}) • {formatDateIndonesian(examDate)}</p>
                                </div>
                                <div className="p-6">
                                    {adminConfig.enableShowScoreImmediately ? (
                                        <>
                                            <div className="text-5xl font-black text-slate-800 mb-2 font-mono">{finalScorePercentage}</div>
                                            <div className="mb-4">
                                                <span className={`px-4 py-1.5 rounded-full text-xs font-black uppercase tracking-widest border inline-flex items-center gap-1.5 ${isPassedKKM ? 'bg-emerald-100 text-emerald-800 border-emerald-300' : 'bg-rose-100 text-rose-800 border-rose-300'}`}>
                                                    {isPassedKKM ? <Check className="w-3.5 h-3.5" /> : <X className="w-3.5 h-3.5" />}
                                                    {isPassedKKM ? 'LULUS KKM' : 'PERLU REMIDIAL'} (KKM: {adminConfig.passScore})
                                                </span>
                                            </div>
                                        </>
                                    ) : (
                                        <div className="my-4 p-4 bg-indigo-50 border border-indigo-200 rounded-2xl text-indigo-950 inline-block max-w-md w-full">
                                            <Check className="w-8 h-8 text-emerald-600 mx-auto mb-2" />
                                            <h3 className="font-bold text-sm">Jawaban Terkirim &amp; Tersimpan</h3>
                                            <p className="text-xs text-slate-600 mt-1">Sesuai aturan ujian, nilai akan diumumkan oleh Guru.</p>
                                        </div>
                                    )}

                                    {/* STATUS NOTIFIKASI SYNC GOOGLE SHEETS */}
                                    {syncStatusMsg && (
                                        <div className="my-2 p-2.5 bg-blue-50 border border-blue-200 rounded-xl text-xs font-semibold text-blue-900 inline-flex items-center gap-1.5">
                                            <Globe className="w-4 h-4 text-blue-600" />
                                            <span>{syncStatusMsg}</span>
                                        </div>
                                    )}

                                    {adminConfig.enableShowScoreImmediately && (
                                        <div className="my-3 p-4 bg-amber-50 rounded-2xl border border-amber-200 inline-block max-w-md w-full">
                                            <h3 className={`text-xl font-bold mb-1 serif ${predikat.color}`}>{predikat.title}</h3>
                                            <p className="text-slate-600 text-xs italic">"{predikat.desc}"</p>
                                        </div>
                                    )}

                                    <div className="flex flex-wrap justify-center gap-3 mt-6">
                                        {adminConfig.enableReviewAnswers && (
                                            <button onClick={() => setShowReviewModal(true)} className="bg-indigo-700 hover:bg-indigo-800 text-white font-bold py-3 px-5 rounded-xl text-sm flex items-center gap-2 shadow cursor-pointer transition-all">
                                                <Eye className="w-4 h-4" /> Review Jawaban &amp; Pembahasan ({shuffledQuestions.length} Soal)
                                            </button>
                                        )}
                                        {adminConfig.enableRemedialMode && !isPassedKKM && (
                                            <button onClick={startRemedialMode} className="bg-rose-600 hover:bg-rose-700 text-white font-bold py-3 px-5 rounded-xl text-sm flex items-center gap-2 shadow cursor-pointer transition-all animate-bounce">
                                                <Refresh className="w-4 h-4" /> Coba Remedial (Soal Salah)
                                            </button>
                                        )}
                                        {adminConfig.enableShowCertificate && (
                                            <button onClick={handleDirectPdfDownload} className="bg-amber-600 hover:bg-amber-700 text-white font-bold py-3 px-5 rounded-xl text-sm flex items-center gap-2 shadow cursor-pointer transition-all">
                                                <Award className="w-4 h-4" /> Download PDF Sertifikat
                                            </button>
                                        )}
                                        <button onClick={handleExportResultJSON} className="bg-slate-800 hover:bg-slate-700 text-slate-100 font-bold py-3 px-5 rounded-xl text-sm flex items-center gap-2 shadow cursor-pointer transition-all">
                                            <Download className="w-4 h-4 text-amber-400" /> Export Rekap Hasil (JSON)
                                        </button>
                                        <button onClick={handleRestartExam} className="bg-emerald-700 hover:bg-emerald-600 text-white font-bold py-3 px-5 rounded-xl text-sm flex items-center gap-2 shadow cursor-pointer transition-all">
                                            <Refresh className="w-4 h-4" /> Kembali ke Beranda Ujian
                                        </button>
                                    </div>
                                </div>
                            </div>

                            {/* HIDDEN CONTAINER FOR HTML2PDF CERTIFICATE EXPORT */}
                            <div style={{ position: 'absolute', left: '-9999px', top: '-9999px' }}>
                                <div id="printable-certificate" style={{ width: '800px', padding: '40px', backgroundColor: '#ffffff', color: '#0f172a', fontFamily: 'Merriweather, serif', border: '8px double #1e293b' }}>
                                    <div style={{ border: '2px solid #d97706', padding: '30px', textAlign: 'center', borderRadius: '12px' }}>
                                        <h1 style={{ fontSize: '24px', fontWeight: 'bold', color: '#78350f', textTransform: 'uppercase', tracking: '2px', marginBottom: '8px' }}>SERTIFIKAT HASIL ASESMEN</h1>
                                        <p style={{ fontSize: '12px', fontStyle: 'italic', color: '#475569', marginBottom: '24px' }}>{appConfigState.schoolName} — {appConfigState.subjectName}</p>
                                        <div style={{ margin: '24px 0' }}>
                                            <p style={{ fontSize: '11px', textTransform: 'uppercase', color: '#64748b' }}>Diberikan Kepada:</p>
                                            <h2 style={{ fontSize: '22px', fontWeight: 'bold', color: '#0f172a', margin: '4px 0' }}>{studentName}</h2>
                                            <p style={{ fontSize: '13px', color: '#475569' }}>Kelas: {studentClass}</p>
                                        </div>
                                        <div style={{ margin: '24px 0', padding: '16px', backgroundColor: '#fffbeb', borderRadius: '12px', border: '1px solid #fde68a', display: 'inline-block', minWidth: '220px' }}>
                                            <p style={{ fontSize: '11px', fontWeight: 'bold', color: '#64748b', textTransform: 'uppercase' }}>Nilai Akhir HOTS</p>
                                            <p style={{ fontSize: '36px', fontWeight: '900', color: '#0f172a', margin: '4px 0', fontFamily: 'monospace' }}>{finalScorePercentage} / 100</p>
                                            <p style={{ fontSize: '12px', fontWeight: 'bold', textTransform: 'uppercase', color: isPassedKKM ? '#047857' : '#be123c' }}>
                                                {isPassedKKM ? 'LULUS KKM' : 'PERLU REMIDIAL'}
                                            </p>
                                        </div>
                                        <div style={{ marginTop: '30px', paddingTop: '20px', borderTop: '1px solid #cbd5e1', display: 'flex', justifyContent: 'space-between', fontSize: '11px', color: '#475569' }}>
                                            <div style={{ textAlign: 'left' }}>
                                                <p>Tanggal: {formatDateIndonesian(examDate)}</p>
                                                <p>Ujian: {appConfigState.examTitle}</p>
                                            </div>
                                            <div style={{ textAlign: 'right' }}>
                                                <p style={{ fontWeight: 'bold' }}>{appConfigState.teacherName}</p>
                                                <p style={{ fontSize: '10px', color: '#94a3b8' }}>Master CBT Platform</p>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                            </div>

                            {/* REVIEW MODAL */}
                            {showReviewModal && (
                                <div className="fixed inset-0 bg-slate-900/80 backdrop-blur-md z-50 flex items-center justify-center p-4">
                                    <div className="bg-white rounded-3xl max-w-4xl w-full p-6 shadow-2xl border-4 border-indigo-500 max-h-[90vh] flex flex-col">
                                        <div className="flex justify-between items-center pb-3 mb-4 border-b">
                                            <h3 className="font-bold text-xl serif flex items-center gap-2">
                                                <Eye className="w-5 h-5 text-indigo-600" /> Review Pembahasan Asesmen HOTS
                                            </h3>
                                            <button onClick={() => setShowReviewModal(false)}><X className="w-5 h-5"/></button>
                                        </div>

                                        <div className="overflow-y-auto custom-scroll flex-grow pr-2 space-y-4">
                                            {shuffledQuestions.map((q, idx) => {
                                                const answerData = userAnswers[idx];
                                                const isUserCorrect = answerData && answerData.isCorrect;
                                                return (
                                                    <div key={q.id || idx} className={`p-4 rounded-2xl border-2 ${isUserCorrect ? 'bg-emerald-50 border-emerald-300' : 'bg-rose-50 border-rose-300'}`}>
                                                        <div className="flex justify-between text-xs font-bold mb-2">
                                                            <span className="flex items-center gap-1">
                                                                {isUserCorrect ? <Check className="w-3.5 h-3.5 text-emerald-600" /> : <X className="w-3.5 h-3.5 text-rose-600" />}
                                                                Soal {idx + 1}: {isUserCorrect ? 'Benar' : 'Salah'}
                                                            </span>
                                                            <span className="uppercase text-slate-500">{q.category || 'Materi'}</span>
                                                        </div>
                                                        {q.scenario && <p className="text-xs italic bg-white p-3 rounded-xl border mb-2">"{q.scenario}"</p>}
                                                        {adminConfig.enableImageStimulus && q.imageUrl && q.imageUrl.trim() !== '' && (
                                                            <div className="mb-2 rounded-xl overflow-hidden border bg-slate-50 flex justify-center p-2">
                                                                <img src={q.imageUrl} alt="Stimulus Image" className="max-h-48 object-contain rounded-lg" />
                                                            </div>
                                                        )}
                                                        <h4 className="font-bold text-sm mb-2 serif">{q.question}</h4>
                                                        <div className="space-y-1 text-xs mb-3">
                                                            {q.options.map((opt, oIdx) => {
                                                                const correctKeys = getCorrectKeys(q);
                                                                const isKey = correctKeys.includes(oIdx);
                                                                const isSelected = answerData && answerData.selectedIndices && answerData.selectedIndices.includes(oIdx);
                                                                let style = "bg-white border-slate-200";
                                                                if (isKey) style = "bg-emerald-100 border-emerald-500 font-bold text-emerald-950";
                                                                else if (isSelected) style = "bg-rose-100 border-rose-500 line-through text-rose-950";
                                                                return <div key={oIdx} className={`p-2 rounded-lg border flex justify-between ${style}`}><span>{opt}</span>{isKey && <span className="text-[10px] text-emerald-700 font-bold">(Kunci Jawaban)</span>}</div>;
                                                            })}
                                                        </div>
                                                        <div className="p-3 bg-indigo-50 rounded-xl text-xs text-indigo-950">
                                                            <strong>Pembahasan TKA Kemendikdasmen:</strong> {q.explanation || 'Tidak ada penjelasan.'}
                                                        </div>
                                                    </div>
                                                );
                                            })}
                                        </div>
                                        <button onClick={() => setShowReviewModal(false)} className="w-full mt-3 py-2.5 bg-indigo-600 text-white font-bold rounded-xl">Tutup Review</button>
                                    </div>
                                </div>
                            )}

                            {/* VISUAL CHART PENGUASAAN MATERI */}
                            <div className="bg-white rounded-3xl shadow-xl border border-slate-200 p-6">
                                <div className="flex items-center gap-3 mb-6 pb-3 border-b border-slate-100">
                                    <BarChart className="w-6 h-6 text-amber-600" />
                                    <div>
                                        <h2 className="text-xl font-bold text-slate-800 serif">Visual Chart Penguasaan Materi (CP Sejarah)</h2>
                                        <p className="text-slate-500 text-xs">Analisis Capaian Pembelajaran per Modul ({shuffledQuestions.length} Soal)</p>
                                    </div>
                                </div>
                                <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
                                    {moduleMastery.map((mod) => (
                                        <div key={mod.id} className="p-4 rounded-2xl border border-slate-200 bg-slate-50">
                                            <div className="flex justify-between items-start mb-2">
                                                <div className="flex items-center gap-2">
                                                    <div className="p-2 bg-slate-900 rounded-xl">
                                                        {renderModuleIcon(mod.iconType)}
                                                    </div>
                                                    <div>
                                                        <h3 className="font-bold text-slate-900 text-xs serif">{mod.title}</h3>
                                                        <span className="text-[10px] text-slate-400 font-medium">{mod.subtitle}</span>
                                                    </div>
                                                </div>
                                                <span className={`px-2 py-0.5 rounded-full text-[10px] font-bold border ${mod.badge.bg}`}>{mod.badge.text}</span>
                                            </div>
                                            <div className="my-2">
                                                <div className="flex justify-between text-xs font-bold text-slate-600 mb-1">
                                                    <span>Benar: {mod.correct}/{mod.total} Soal</span>
                                                    <span className="font-mono font-black">{mod.percentage}%</span>
                                                </div>
                                                <div className="w-full bg-slate-200 rounded-full h-3 overflow-hidden">
                                                    <div className={`bg-gradient-to-r ${mod.gradient} h-full transition-all duration-700`} style={{ width: `${mod.percentage}%` }}></div>
                                                </div>
                                            </div>
                                        </div>
                                    ))}
                                </div>
                            </div>
                        </div>
                    </div>
                );
            }

            const currentQ = shuffledQuestions[currentQIndex];
            const isCurrentFlagged = !!flaggedQuestions[currentQIndex];

            const totalAnsweredCount = Object.keys(userAnswers).length;
            const totalFlaggedCount = Object.values(flaggedQuestions).filter(Boolean).length;
            const totalUnansweredCount = shuffledQuestions.length - totalAnsweredCount;

            return (
                <div className={`flex-grow py-6 px-4 md:px-0 transition-colors duration-300 ${isDarkMode ? 'bg-slate-950 text-slate-100' : 'bg-slate-50 text-slate-800'}`}>
                    <div className="max-w-3xl mx-auto flex flex-col h-full">
                        
                        {/* HEADER DASHBOARD UJIAN */}
                        <div className={`flex justify-between items-center mb-4 px-4 py-3 rounded-2xl border text-xs font-semibold ${isDarkMode ? 'bg-slate-900 border-slate-800 text-amber-300' : 'bg-amber-100/80 border-amber-200 text-amber-900'}`}>
                            <div className="flex items-center gap-2">
                                <User className="w-4 h-4 text-amber-600" />
                                <span>{studentName} ({studentClass})</span>
                            </div>
                            <div className="flex items-center gap-2">
                                {adminConfig.enableThemeToggle && (
                                    <button onClick={() => setIsDarkMode(!isDarkMode)} className="p-1.5 rounded-xl bg-slate-800 text-amber-300 hover:bg-slate-700 transition-all">
                                        {isDarkMode ? <Sun className="w-4 h-4" /> : <Moon className="w-4 h-4" />}
                                    </button>
                                )}
                                <span className={`px-2.5 py-1 rounded-full font-bold font-mono flex items-center gap-1.5 transition-all ${timeLeft <= 300 ? 'bg-rose-600 text-white animate-pulse border-rose-400' : 'bg-slate-800 text-amber-300'}`}>
                                    <Clock className={`w-3.5 h-3.5 ${timeLeft <= 300 ? 'text-white' : 'text-amber-400'}`} />
                                    <span>{formatTime(timeLeft)}</span>
                                </span>
                            </div>
                        </div>

                        {/* TIMER WARNING BANNER JIKA SISA WAKTU < 5 MENIT */}
                        {timeLeft <= 300 && (
                            <div className="mb-3 p-3 bg-rose-600 text-white rounded-2xl text-xs font-extrabold flex items-center justify-center gap-2 animate-pulse shadow-lg">
                                <Clock className="w-4 h-4" />
                                <span>PERHATIAN: Waktu ujian tersisa kurang dari 5 menit ({formatTime(timeLeft)})! Segera selesaikan dan simpan jawaban Anda.</span>
                            </div>
                        )}

                        {/* SUB-HEADER NAVIGASI BAR */}
                        <div className="flex justify-between items-center mb-3 px-2 text-xs font-bold">
                            <button 
                                onClick={() => setShowNavGridModal(true)}
                                className="px-3.5 py-1.5 bg-indigo-700 hover:bg-indigo-600 text-white rounded-xl flex items-center gap-1.5 shadow cursor-pointer transition-all"
                            >
                                <Grid className="w-4 h-4" />
                                <span>Grid Navigasi ({currentQIndex + 1}/{shuffledQuestions.length})</span>
                            </button>

                            <div className="flex gap-2 text-[11px]">
                                <span className="bg-emerald-100 text-emerald-900 px-2.5 py-0.5 rounded-full border border-emerald-300 font-bold flex items-center gap-1">
                                    <Check className="w-3 h-3 text-emerald-700" /> Terjawab: {totalAnsweredCount}
                                </span>
                                {totalFlaggedCount > 0 && (
                                    <span className="bg-amber-100 text-amber-900 px-2.5 py-0.5 rounded-full border border-amber-300 font-bold animate-pulse flex items-center gap-1">
                                        <Flag className="w-3 h-3 text-amber-700" /> Ragu: {totalFlaggedCount}
                                    </span>
                                )}
                            </div>
                        </div>

                        {/* MAIN QUESTION CARD */}
                        <div className={`rounded-3xl shadow-xl border-b-4 p-6 flex-grow flex flex-col slide-up ${isDarkMode ? 'bg-slate-900 border-amber-600/40' : 'bg-white border-amber-200'} ${adminConfig.enableDisableSelection ? 'select-none' : ''}`}>
                            <div className="flex justify-between items-center mb-4">
                                <div className="flex flex-wrap gap-2">
                                    <span className="bg-slate-800 text-amber-300 text-xs font-bold px-3 py-1 rounded-full uppercase">{currentQ.category || 'Materi'}</span>
                                    <span className="bg-amber-100 text-amber-800 text-xs font-bold px-3 py-1 rounded-full uppercase">
                                        {currentQ.type === 'multiple' ? 'Pilihan Ganda Kompleks' : currentQ.type === 'true_false' ? 'Benar / Salah' : 'Pilihan Ganda'}
                                    </span>
                                </div>
                                {isCurrentFlagged && (
                                    <span className="text-xs font-bold bg-amber-400 text-slate-950 px-2.5 py-1 rounded-full flex items-center gap-1 shadow animate-pulse">
                                        <Flag className="w-3.5 h-3.5 fill-current" /> Ragu-Ragu
                                    </span>
                                )}
                            </div>

                            {currentQ.scenario && (
                                <div className={`p-5 rounded-2xl border-l-4 border-amber-500 mb-4 text-sm leading-relaxed serif italic ${isDarkMode ? 'bg-slate-800' : 'bg-amber-50'}`}>
                                    "{currentQ.scenario}"
                                </div>
                            )}

                            {adminConfig.enableImageStimulus && currentQ.imageUrl && currentQ.imageUrl.trim() !== '' && (
                                <div className="mb-4 rounded-2xl overflow-hidden border border-slate-200 bg-slate-100/50 flex justify-center p-3">
                                    <img src={currentQ.imageUrl} alt="Stimulus Soal" className="max-h-72 object-contain rounded-xl shadow-sm" />
                                </div>
                            )}

                            <h2 className="text-lg md:text-xl font-bold leading-snug mb-4 serif">{currentQ.question}</h2>

                            {/* OPSI JAWABAN */}
                            <div className="space-y-3 flex-grow mb-6">
                                {currentQ.options.map((opt, index) => {
                                    const isSelected = selectedIndices.includes(index);
                                    let style = isSelected ? "border-amber-500 bg-amber-50 text-amber-900 font-semibold" : "border-slate-200 hover:bg-amber-50/50";
                                    return (
                                        <button key={index} onClick={() => handleOptionClick(index)} className={`w-full text-left p-4 rounded-xl border-2 transition-all flex items-start gap-3 text-sm cursor-pointer ${style}`}>
                                            <div className={`mt-0.5 w-5 h-5 flex-shrink-0 flex items-center justify-center border-2 ${currentQ.type === 'multiple' ? 'rounded-md' : 'rounded-full'} ${isSelected ? 'border-amber-600 bg-amber-600 text-white' : 'border-slate-400 bg-white'}`}>
                                                {isSelected && <Check className="w-3.5 h-3.5" />}
                                            </div>
                                            <span>{opt}</span>
                                        </button>
                                    );
                                })}
                            </div>

                            {/* NAVIGATION & ACTION FOOTER BUTTONS */}
                            <div className={`grid gap-2 ${adminConfig.enableFlagQuestion !== false ? 'grid-cols-1 sm:grid-cols-3' : 'grid-cols-1 sm:grid-cols-2'}`}>
                                <button 
                                    onClick={() => jumpToQuestion(currentQIndex - 1)}
                                    disabled={currentQIndex === 0}
                                    className={`py-3 px-4 rounded-xl font-bold text-xs flex items-center justify-center gap-1.5 transition-all ${currentQIndex === 0 ? 'bg-slate-200 text-slate-400 cursor-not-allowed opacity-50' : 'bg-slate-800 text-slate-200 hover:bg-slate-700 cursor-pointer'}`}
                                >
                                    <ArrowLeft className="w-4 h-4" />
                                    <span>Soal Sebelumnya</span>
                                </button>

                                {adminConfig.enableFlagQuestion !== false && (
                                    <button 
                                        onClick={toggleFlagCurrentQuestion}
                                        className={`py-3 px-4 rounded-xl font-extrabold text-xs flex items-center justify-center gap-1.5 shadow transition-all cursor-pointer ${isCurrentFlagged ? 'bg-amber-400 text-slate-950 border border-amber-500' : 'bg-slate-200 text-slate-700 hover:bg-amber-100'}`}
                                    >
                                        <Flag className={`w-4 h-4 ${isCurrentFlagged ? 'fill-current' : ''}`} />
                                        <span>{isCurrentFlagged ? 'Hapus Ragu' : 'Tandai Ragu-Ragu'}</span>
                                    </button>
                                )}

                                <button 
                                    onClick={handleSaveAnswer} 
                                    disabled={selectedIndices.length === 0} 
                                    className={`py-3 px-4 rounded-xl font-bold text-xs flex items-center justify-center gap-2 shadow-lg transition-all ${selectedIndices.length === 0 ? 'bg-slate-300 text-slate-500 cursor-not-allowed' : 'bg-amber-700 hover:bg-amber-800 text-white cursor-pointer'}`}
                                >
                                    <span>{currentQIndex + 1 >= shuffledQuestions.length ? 'Selesai Ujian' : 'Simpan & Lanjut'}</span>
                                    <ArrowRight className="w-4 h-4" />
                                </button>
                            </div>
                        </div>

                        {/* MODAL GRID NAVIGASI NOMOR SOAL */}
                        {showNavGridModal && (
                            <div className="fixed inset-0 bg-slate-950/80 backdrop-blur-sm z-50 flex items-center justify-center p-4 fade-in">
                                <div className="bg-slate-900 border-2 border-amber-500/50 text-slate-100 rounded-3xl max-w-xl w-full p-6 shadow-2xl max-h-[85vh] flex flex-col">
                                    <div className="flex justify-between items-center pb-3 mb-4 border-b border-slate-800">
                                        <div>
                                            <h3 className="font-bold text-lg text-amber-400 flex items-center gap-2">
                                                <Grid className="w-5 h-5" /> Grid Navigasi Soal CBT
                                            </h3>
                                            <p className="text-slate-400 text-xs">Klik nomor soal untuk melompat langsung</p>
                                        </div>
                                        <button onClick={() => setShowNavGridModal(false)} className="p-2 bg-slate-800 rounded-xl hover:bg-slate-700"><X className="w-5 h-5"/></button>
                                    </div>

                                    {/* KETETAPAN WARNA LEGEND */}
                                    <div className="flex flex-wrap gap-2 text-[10px] mb-4 p-3 bg-slate-800 rounded-xl">
                                        <span className="flex items-center gap-1.5"><span className="w-3 h-3 rounded bg-emerald-600 inline-block"></span> Terjawab ({totalAnsweredCount})</span>
                                        <span className="flex items-center gap-1.5"><span className="w-3 h-3 rounded bg-amber-400 inline-block"></span> Ragu-Ragu ({totalFlaggedCount})</span>
                                        <span className="flex items-center gap-1.5"><span className="w-3 h-3 rounded bg-slate-700 inline-block"></span> Belum ({totalUnansweredCount})</span>
                                        <span className="flex items-center gap-1.5"><span className="w-3 h-3 rounded border-2 border-indigo-400 inline-block"></span> Sedang Dibuka</span>
                                    </div>

                                    {/* GRID NUMBERS */}
                                    <div className="grid grid-cols-5 sm:grid-cols-8 gap-2 overflow-y-auto custom-scroll p-1 flex-grow">
                                        {shuffledQuestions.map((q, idx) => {
                                            const isAns = !!userAnswers[idx];
                                            const isFlag = !!flaggedQuestions[idx];
                                            const isCurrent = currentQIndex === idx;

                                            let btnStyle = "bg-slate-800 text-slate-300 border-slate-700";
                                            if (isFlag) btnStyle = "bg-amber-400 text-slate-950 font-black animate-pulse border-amber-500";
                                            else if (isAns) btnStyle = "bg-emerald-600 text-white font-bold border-emerald-500";

                                            if (isCurrent) btnStyle += " ring-4 ring-indigo-400 scale-105";

                                            return (
                                                <button 
                                                    key={idx}
                                                    onClick={() => jumpToQuestion(idx)}
                                                    className={`h-11 rounded-xl font-mono text-xs flex flex-col items-center justify-center relative border transition-all cursor-pointer ${btnStyle}`}
                                                >
                                                    <span>{idx + 1}</span>
                                                    {isFlag && <span className="absolute top-0.5 right-0.5"><Flag className="w-2.5 h-2.5 fill-current text-slate-950" /></span>}
                                                </button>
                                            );
                                        })}
                                    </div>

                                    <div className="pt-4 mt-2 border-t border-slate-800 flex gap-2">
                                        <button 
                                            onClick={() => { setShowNavGridModal(false); setShowConfirmSubmitModal(true); }}
                                            className="w-full py-3 bg-amber-600 hover:bg-amber-500 text-white font-bold rounded-xl text-xs cursor-pointer transition-all"
                                        >
                                            Selesaikan Ujian Sekarang
                                        </button>
                                    </div>
                                </div>
                            </div>
                        )}

                        {/* MODAL KONFIRMASI SELESAI UJIAN */}
                        {showConfirmSubmitModal && (
                            <div className="fixed inset-0 bg-slate-950/85 backdrop-blur-md z-50 flex items-center justify-center p-4 fade-in">
                                <div className="bg-slate-900 border-2 border-amber-500 rounded-3xl max-w-md w-full p-6 shadow-2xl text-center text-slate-100">
                                    <h3 className="text-xl font-bold text-amber-400 mb-2 serif flex items-center justify-center gap-2">
                                        <Check className="w-5 h-5 text-amber-400" /> Konfirmasi Selesai Ujian
                                    </h3>
                                    <p className="text-xs text-slate-300 mb-4">Apakah Anda yakin ingin mengakhiri dan mengirim hasil ujian ini?</p>

                                    <div className="bg-slate-800 p-4 rounded-2xl text-xs space-y-2 mb-6 text-left border border-slate-700">
                                        <div className="flex justify-between">
                                            <span className="text-slate-400">Total Soal:</span>
                                            <span className="font-bold">{shuffledQuestions.length} Soal</span>
                                        </div>
                                        <div className="flex justify-between text-emerald-400 font-bold">
                                            <span>Sudah Terjawab:</span>
                                            <span>{totalAnsweredCount} Soal</span>
                                        </div>
                                        {totalFlaggedCount > 0 && (
                                            <div className="flex justify-between text-amber-400 font-bold">
                                                <span>Ragu-Ragu:</span>
                                                <span>{totalFlaggedCount} Soal</span>
                                            </div>
                                        )}
                                        {totalUnansweredCount > 0 && (
                                            <div className="flex justify-between text-rose-400 font-bold">
                                                <span>Belum Dijawab:</span>
                                                <span>{totalUnansweredCount} Soal</span>
                                            </div>
                                        )}
                                    </div>

                                    {(totalUnansweredCount > 0 || totalFlaggedCount > 0) && (
                                        <p className="text-xs font-bold text-amber-300 p-2 bg-amber-500/10 rounded-xl mb-4 border border-amber-500/30 flex items-center justify-center gap-1.5">
                                            <Shield className="w-4 h-4 text-amber-400" />
                                            <span>Perhatian: Masih ada soal ragu-ragu atau belum dijawab!</span>
                                        </p>
                                    )}

                                    <div className="grid grid-cols-2 gap-3">
                                        <button 
                                            onClick={() => setShowConfirmSubmitModal(false)}
                                            className="py-3 bg-slate-800 hover:bg-slate-700 text-slate-200 font-bold rounded-xl text-xs cursor-pointer transition-all"
                                        >
                                            Kembali Periksa
                                        </button>
                                        <button 
                                            onClick={() => { setShowConfirmSubmitModal(false); setQuizFinished(true); }}
                                            className="py-3 bg-amber-600 hover:bg-amber-500 text-white font-extrabold rounded-xl text-xs cursor-pointer shadow-lg transition-all"
                                        >
                                            Kirim &amp; Selesai Ujian
                                        </button>
                                    </div>
                                </div>
                            </div>
                        )}

                        {/* TOAST AUTO-SAVE NOTIFICATION */}
                        {toastMsg && (
                            <div className="fixed bottom-6 right-6 bg-slate-900 text-amber-300 px-4 py-3 rounded-2xl shadow-2xl border border-amber-500/50 text-xs font-bold flex items-center gap-2.5 z-50 animate-bounce">
                                <Check className="w-4 h-4 text-emerald-400 shrink-0" />
                                <span>{toastMsg}</span>
                            </div>
                        )}

                    </div>
                </div>
            );
        }

        // 🛡️ REACT ERROR BOUNDARY UNTUK MENCEGAH LAYAR PUTIH DI IFRAME GOOGLE SITES
        class AppErrorBoundary extends React.Component {
            constructor(props) {
                super(props);
                this.state = { hasError: false, errorDetails: '' };
            }
            static getDerivedStateFromError(error) {
                return { hasError: true };
            }
            componentDidCatch(error, errorInfo) {
                console.error("CBT System Error:", error, errorInfo);
                this.setState({ errorDetails: error ? error.toString() : '' });
            }
            render() {
                if (this.state.hasError) {
                    return (
                        <div className="min-h-screen bg-slate-900 text-white p-6 flex flex-col items-center justify-center text-center">
                            <div className="max-w-md w-full bg-slate-800 border border-amber-500/50 rounded-3xl p-6 shadow-2xl space-y-4">
                                <div className="p-3 bg-amber-500/20 text-amber-300 rounded-2xl inline-block">
                                    <Shield className="w-8 h-8 mx-auto" />
                                </div>
                                <h3 className="text-xl font-bold text-white">Sistem Asesmen Siap Dimuat</h3>
                                <p className="text-xs text-slate-300 leading-relaxed">
                                    Aplikasi berjalan dalam mode terisolasi (Google Sites / Iframe). Silakan muat ulang halaman untuk mengaktifkan kembali tampilan soal.
                                </p>
                                <button 
                                    onClick={() => window.location.reload()} 
                                    className="px-5 py-2.5 bg-amber-600 hover:bg-amber-500 text-white font-bold text-xs rounded-xl transition-all cursor-pointer shadow"
                                >
                                    Muat Ulang Asesmen
                                </button>
                            </div>
                        </div>
                    );
                }
                return this.props.children;
            }
        }

        const root = ReactDOM.createRoot(document.getElementById('root'));
        root.render(
            <AppErrorBoundary>
                <MasterQuizApp />
            </AppErrorBoundary>
        );
    </script>
</body>
</html>
