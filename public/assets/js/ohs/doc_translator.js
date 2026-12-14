/**
 * HSE Management System by zeroharm.tech Document & UI Multi-Language Translator (ID | EN | 中文)
 * Instant trilingual dictionary + optional live paragraph translation with cache
 */
(function () {
    const STORAGE_KEY = 'zeroharm_doc_lang';
    const origMap = new WeakMap();
    const cache = {};
    let currentLang = localStorage.getItem(STORAGE_KEY) || 'id';
    if (!['id', 'en', 'zh'].includes(currentLang)) currentLang = 'id';

    const DICT = [
        ['Document Control', 'Document Control', '文档控制中心'],
        ['Home', 'Home', '首页'],
        ['New/Updated Last 30 Days', 'New/Updated Last 30 Days', '近30天新增/更新'],
        ['Coming Due', 'Coming Due', '即将到期'],
        ['Overdue', 'Overdue', '已逾期'],
        ['Approvals', 'Approvals', '审批中心'],
        ['Archive', 'Archive', '归档文件'],
        ['+ Create Document', '+ Create Document', '+ 新建文档'],
        ['+ Ajukan Dokumen (PPD)', '+ Submit Document (PPD)', '+ 提交文档申请 (PPD)'],
        ['Upload File', 'Upload File', '上传文件'],
        ['Dashboard K3', 'HSE Dashboard', 'HSE 仪表板'],
        ['Ecosystem', 'Ecosystem', '生态系统'],
        ['Tema', 'Theme', '主题'],
        ['Common Tags', 'Common Tags', '常用标签'],
        ['Division Folders (File Explorer)', 'Division Folders (File Explorer)', '部门文件夹 (文件浏览器)'],
        ['+ New Folder', '+ New Folder', '+ 新建文件夹'],
        ['Document Control Information', 'Document Control Information', '文档控制统计信息'],
        ['# Total Docs', '# Total Docs', '文档总数'],
        ['# Processed Last 30 Days', '# Processed Last 30 Days', '近30天处理数'],
        ['# Docs per Month', '# Docs per Month', '每月文档趋势'],
        ['# Documents by DocLevel (Level 1–6)', '# Documents by DocLevel (Level 1–6)', '按层级分类文档 (1–6级)'],
        ['Controlled Documents Registry', 'Controlled Documents Registry', '受控文档登记表'],
        ['Document No.', 'Document No.', '文档编号'],
        ['Title', 'Title', '文档标题'],
        ['Level / Category', 'Level / Category', '层级 / 类别'],
        ['Dept', 'Dept', '部门'],
        ['Rev', 'Rev', '版本'],
        ['Status', 'Status', '状态'],
        ['Action', 'Action', '操作'],
        ['Buka', 'Open', '打开'],
        ['Buka PDF', 'Open PDF', '打开 PDF'],
        ['Edit', 'Edit', '编辑'],
        ['Hapus', 'Delete', '删除'],
        ['1. Policies', '1. Policies', '1. 政策方针 (Policies)'],
        ['2. Standards', '2. Standards', '2. 公司标准 (Standards)'],
        ['3. Procedure, Guideline', '3. Procedure, Guideline', '3. 程序与指南 (Procedure)'],
        ['4. SOP, Work Method', '4. SOP, Work Method', '4. 标准作业程序 (SOP)'],
        ['5. Flow Diagrams', '5. Flow Diagrams', '5. 流程图 (Flow Diagrams)'],
        ['6.1 Form', '6.1 Form', '6.1 表单 (Form)'],
        ['6.2 Template', '6.2 Template', '6.2 模板 (Template)'],
        ['6.3 Table', '6.3 Table', '6.3 表格 (Table)'],
        ['6.4 Matrix', '6.4 Matrix', '6.4 矩阵 (Matrix)'],
        ['6.5 Checklist', '6.5 Checklist', '6.5 检查表 (Checklist)'],
        ['6.6 Training Module', '6.6 Training Module', '6.6 培训模块 (Training)'],
        ['External Document / SDS', 'External Document / SDS', '外部文档 / 安全数据表 (SDS)'],

        ['Laporan Inspeksi Baru', 'Report New Inspection', '提交新检查报告'],
        ['Info Inspeksi', 'Inspection Info', '检查信息'],
        ['Lokasi & Tim', 'Location & Team', '地点与团队'],
        ['Temuan & Foto', 'Findings & Photo', '发现与照片'],
        ['Tindakan & Notifikasi', 'Action & Notify', '整改与通知'],
        ['Diinput Oleh (Inspektor)', 'Entered By (Inspector)', '录入人 (检查员)'],
        ['Jenis Inspeksi', 'Type of Inspection', '检查类型'],
        ['Kategori Inspeksi', 'Category of Inspection', '检查类别'],
        ['Judul Inspeksi', 'Inspection Title', '检查标题'],
        ['Tanggal Inspeksi Aktual', 'Actual Inspection Date', '实际检查日期'],
        ['Waktu Inspeksi Aktual', 'Actual Inspection Time', '实际检查时间'],
        ['Area / Fasilitas yang Diinspeksi', 'Area / Facility Inspected', '受检区域 / 设施'],
        ['Lokasi / Zona', 'Location / Zone', '位置 / 区域'],
        ['Lokasi Spesifik', 'Specific Location', '具体位置'],
        ['Departemen Penanggung Jawab (Divisi)', 'Department Responsible (Division)', '责任部门 (事业部)'],
        ['Anggota Tim Inspeksi (Opsional)', 'Inspection Team Members (Optional)', '检查组成员 (可选)'],
        ['Hasil Temuan', 'Finding Result', '检查结果'],
        ['Temuan Positif / Ringkasan Inspeksi', 'Positive Findings / Inspection Summary', '正面发现 / 检查摘要'],
        ['Lampiran File', 'File Attachments', '附件文件'],
        ['Tambah File', 'Add File(s)', '添加文件'],
        ['Penyimpanan File', 'File Storage', '文件存储'],
        ['Kategori', 'Category', '类别'],
        ['Deskripsi File', 'File Description', '文件描述'],
        ['Tindakan untuk Temuan Negatif (Opsional — Sinkron ke My Open Actions)', 'Action for Negative Finding (Optional — Syncs to My Open Actions)', '负面发现整改措施 (可选 — 同步至我的待办)'],
        ['Judul Tindakan', 'Action Title', '措施标题'],
        ['Deskripsi Tindakan / Rencana Perbaikan', 'Action Description / Corrective Plan', '整改措施描述 / 纠正计划'],
        ['Tugaskan Kepada (PIC)', 'Assign To (PIC)', '指派给 (负责人)'],
        ['Prioritas', 'Priority', '优先级'],
        ['Target Batas Waktu', 'Target Due Date', '目标截止日期'],
        ['Orang yang Diberitahu (Email / WhatsApp)', 'Person(s) to Notify (Email / WhatsApp)', '通知人员 (邮件 / WhatsApp)'],
        ['Kirim Email', 'Send Email', '发送邮件'],
        ['Kirim WhatsApp', 'Send WhatsApp', '发送 WhatsApp'],
        ['Tutup Laporan Langsung', 'Close Record Immediately', '立即关闭记录'],
        ['Sebelumnya', 'Previous', '上一步'],
        ['Langkah Berikutnya', 'Next Step', '下一步'],
        ['Kirim Inspeksi', 'Submit Inspection', '提交检查报告'],
        ['Panduan', 'Tutorial', '操作指南'],
        ['Set Semua OK', 'Set All OK', '全部设为 OK'],
        ['Batal', 'Cancel', '取消'],

        ['Inspeksi Pra-Penggunaan', 'Pre-Use Inspection', '使用前检查'],
        ['Hub Inspeksi Pra-Penggunaan', 'Pre-Use Inspection Hub', '使用前检查中心'],
        ['Modul Peralatan Pra-Penggunaan', 'Pre-Use Equipment Module', '使用前设备模块'],
        ['ID Peralatan / Unit', 'Equipment / Unit ID', '设备 / 编号'],
        ['Nama Inspektur', 'Inspector Name', '检查员姓名'],
        ['Tanggal Inspeksi', 'Inspection Date', '检查日期'],
        ['Waktu Inspeksi', 'Inspection Time', '检查时间'],
        ['Proyek / Area', 'Project / Area', '项目 / 区域'],
        ['Info Peralatan', 'Equipment Info', '设备信息'],
        ['Daftar Periksa', 'Checklist', '检查表'],
        ['Catatan & Foto', 'Notes & Photo', '备注与照片'],
        ['Tinjau & Kirim', 'Review & Submit', '审核并提交'],
        ['Kirim Pra-Penggunaan', 'Submit Pre-Use', '提交使用前检查'],
        ['Terkunci', 'Locked', '已锁定'],
        ['Catatan Inspeksi / Ringkasan Kerusakan', 'Inspection Notes / Defect Summary', '检查备注 / 缺陷摘要'],
        ['Bukti Foto (Unggah Ganda — JPG, PNG, PDF)', 'Photo Evidence (Multiple Upload — JPG, PNG, PDF)', '照片证据 (多图上传 — JPG, PNG, PDF)'],
        ['NOMOR INSPEKSI', 'INSPECTION NUMBER', '检查编号'],
        ['TANGGAL INPUT', 'DATE ENTERED', '录入日期'],
        ['INSPEKTUR', 'INSPECTOR', '检查员'],
        ['MODUL PRA-PENGGUNAAN', 'PRE-USE MODULE', '使用前模块'],
        ['RUANG LINGKUP / KATEGORI', 'SCOPE / CATEGORY', '范围 / 类别'],
        ['TANGGAL INSPEKSI', 'INSPECTION DATE', '检查日期'],
        ['ID PERALATAN / UNIT', 'EQUIPMENT / UNIT ID', '设备 / 单元编号'],
        ['PROYEK / AREA', 'PROJECT / AREA', '项目 / 区域'],
        ['KONDISI', 'CONDITION', '设备状态'],
        ['SKOR / STATUS', 'SCORE / STATUS', '评分 / 状态'],
        ['Tutup', 'Close', '关闭'],
        ['Baru', 'New', '新建'],
        ['Kirim Notifikasi (WA / Email)', 'Send Notification (WA / Email)', '发送通知 (WA / 邮件)'],
        ['Duplikat', 'Duplicate', '复制'],
        ['Sematkan', 'Pin', '置顶'],
        ['Simpan ke PDF', 'Save to PDF', '保存为 PDF'],
        ['Catatan Log', 'Log Entries', '操作日志'],
        ['Buka Tampilan Klien Publik', 'Open Public Client View', '打开客户公开视图'],
        ['Hapus Data (Superadmin)', 'Delete Record (Superadmin)', '删除记录 (超级管理员)'],
        ['Hasil Daftar Periksa', 'Checklist Results', '检查表结果'],
        ['Catatan & Ringkasan Temuan', 'Notes & Findings Summary', '备注与发现摘要'],
        ['Lampiran Foto Bukti', 'Photo Evidence Attachments', '照片证据附件'],
        ['Hapus Semua', 'Clear All', '清除全部'],
        ['Daftar Lengkap', 'Full List', '完整列表'],
        ['Hanya Item Terpilih', 'Selected Items Only', '仅已选项目'],
        ['Oke', 'OK', '确定'],
        ['Pilih karyawan aktif...', 'Select active employee...', '选择在职员工...'],
        ['Cari nama...', 'Search name...', '搜索姓名...'],
        ['Filter jabatan...', 'Filter role...', '筛选职位...'],
        ['Cari Badge ID...', 'Search Badge ID...', '搜索工号...'],
        ['Layak Pakai', 'Safe to Use', '合格可用'],
        ['Tidak Layak Pakai', 'Not Safe to Use', '不合格停用'],
        ['Semua Ruang Lingkup', 'All Scopes', '全部范围'],
        ['Tambah / Hapus Kolom', 'Add / Remove Columns', '添加 / 隐藏列'],
        ['Inspektur Pra-Penggunaan Teratas', 'Top Pre-Use Inspectors', '使用前检查排行榜'],
        ['Tampilan Lanjutan', 'Advanced View', '高级分析视图'],
        ['Tampilan Standar', 'Standard View', '标准表格视图'],
        ['Kembali', 'Back', '返回'],
        ['Beranda', 'Home', '首页'],
        ['Informasi Inspeksi Pra-Penggunaan', 'Pre-Use Inspection Information', '使用前检查信息'],
        ['Hasil Verifikasi Daftar Periksa', 'Checklist Verification Results', '检查表核验结果'],
        ['Catatan & Bukti Foto', 'Notes & Photo Evidence', '备注与照片证据'],
        ['Portal Verifikasi Klien', 'Client Verification Portal', '客户核验门户'],
        ['Tanggal', 'Date', '日期'],
        ['Kode Inspeksi', 'Inspection Code', '检查编号'],
        ['Peralatan / Unit', 'Equipment / Unit', '设备 / 单元'],
        ['QR Public', 'QR Public', '公开二维码'],
        ['Catatan', 'Records', '条记录'],
        ['Saring', 'Filter', '筛选'],
        ['Terapkan', 'Apply', '应用'],
        ['Atur Ulang', 'Reset', '重置'],
        ['Rentang Tanggal', 'Date Range', '日期范围'],
        ['Semua Area', 'All Areas', '全部区域'],
        ['Semua Status', 'All Status', '全部状态'],
        ['Semua 27 Modul', 'All 27 Modules', '全部 27 个模块'],
        ['Tambah/Hapus Kolom', 'Add/Remove Columns', '添加/隐藏列'],
        ['Urutkan Multi Kolom', 'Sort Multiple Columns', '多列排序'],
        ['Filter Lanjutan', 'Advanced Filter', '高级筛选'],
        ['Tampilan Lanjutan (Analitik)', 'Advanced View (Analytics)', '高级视图 (数据分析)'],
        ['Kembali ke Tabel', 'Back to Table View', '返回表格视图'],
        ['Ekspor Data (Excel / PDF)', 'Export Data (Excel / PDF)', '导出数据 (Excel / PDF)'],
        ['Buku Panduan (PDF)', 'User Guide (PDF)', '操作手册 (PDF)'],
        ['Filter cepat alat, unit, inspektor...', 'Quick Filter tools, unit, inspector...', '快速搜索设备、编号、检查员...'],
        ['Terkirim', 'Submitted', '已提交'],
        ['Lihat Hasil', 'View Result', '查看结果'],
        ['Log Publik', 'Public Log', '公开记录'],
        ['+ Input Lagi', '+ Submit Another', '+ 继续提交'],
        ['Panduan Pengisian', 'Inspection Tutorial', '填写指南'],
        ['INSPEKTUR / PENGEMUDI', 'INSPECTOR / DRIVER', '检查员 / 驾驶员'],
        ['Formulir Pre-Use Inspection', 'Pre-Use Inspection Forms', '使用前检查表单'],
        ['Cari formulir peralatan...', 'Search pre-use form...', '搜索设备表单...'],

        ['Kembali ke Dashboard', 'Back to Dashboard', '返回仪表板'],
        ['Buka Modul Hazard', 'Open Hazard Module', '打开隐患模块'],
        ['Print / Save PDF', 'Print / Save PDF', '打印 / 导出 PDF'],
        ['Document Level', 'Document Level', '文档层级'],
        ['Revision', 'Revision', '版本号'],
        ['Effective Date', 'Effective Date', '生效日期'],
        ['Control Status', 'Control Status', '受控状态'],
        ['CONTROLLED COPY', 'CONTROLLED COPY', '受控副本'],
        ['1. Tujuan & Ruang Lingkup', '1. Purpose & Scope', '1. 目的与适用范围'],
        ['1. Tujuan (Purpose)', '1. Purpose', '1. 目的'],
        ['2. Ruang Lingkup (Scope)', '2. Scope', '2. 适用范围'],
        ['2. Hierarki Dokumen & Standar Penomoran (Document Control)', '2. Document Hierarchy & Numbering Standard (Document Control)', '2. 文档层级与编号标准 (文档控制)'],
        ['3. Peran & Tanggung Jawab', '3. Roles & Responsibilities', '3. 职责与权限'],
        ['4. Diagram Alir Proses (Referensi Level 5: TTP-HSE-FLW-001)', '4. Process Flow Diagram (Level 5 Ref: TTP-HSE-FLW-001)', '4. 流程图 (第5级参考: TTP-HSE-FLW-001)'],
        ['5. Prosedur Operasional Modul Hazard Reporting', '5. Hazard Reporting Operational Procedure', '5. 隐患报告模块操作程序'],
        ['6. Panduan Pengisian Risk Matrix 5×5, Tabel Konsekuensi & SLA (TTP-HSE-MTX-001)', '6. 5×5 Risk Matrix Guide, Consequence Table & SLA (TTP-HSE-MTX-001)', '6. 5×5 风险矩阵填写指南、后果表与处理时限 (TTP-HSE-MTX-001)'],
        ['6.1. Langkah Pengisian Penilaian Risiko (Hazard Assessment Score)', '6.1. Steps to Complete Risk Assessment (Hazard Assessment Score)', '6.1. 风险评估填写步骤 (隐患评估分数)'],
        ['6.2. Tabel Kriteria Konsekuensi / Dampak (Referensi Level 6: TTP-HSE-TBL-001)', '6.2. Consequence / Impact Criteria Table (Level 6 Ref: TTP-HSE-TBL-001)', '6.2. 后果/影响评估标准表 (第6级参考: TTP-HSE-TBL-001)'],
        ['6.3. Tabel Kriteria Kemungkinan / Probabilitas (Referensi Level 6: TTP-HSE-TBL-002)', '6.3. Likelihood / Probability Criteria Table (Level 6 Ref: TTP-HSE-TBL-002)', '6.3. 可能性/概率评估标准表 (第6级参考: TTP-HSE-TBL-002)'],
        ['6.4. Matriks Penilaian Risiko 5×5 HSE Management System by zeroharm.tech (Referensi Level 6: TTP-HSE-MTX-001)', '6.4. HSE Management System by zeroharm.tech 5×5 Risk Assessment Matrix (Level 6 Ref: TTP-HSE-MTX-001)', '6.4. HSE Management System by zeroharm.tech 5×5 风险评估矩阵 (第6级参考: TTP-HSE-MTX-001)'],
        ['6.5. Klasifikasi Tingkat Risiko & Target Batas Waktu Perbaikan (SLA)', '6.5. Risk Level Classification & Corrective Action SLA', '6.5. 风险等级分类与整改时限 (SLA)'],
        ['7. Protokol Notifikasi, Ekspor Data & Retensi Catatan', '7. Notification Protocol, Data Export & Record Retention', '7. 通知协议、数据导出与记录保存'],
        ['8. Riwayat Revisi Dokumen', '8. Document Revision History', '8. 文档修订历史'],
        ['Disusun Oleh (Prepared By)', 'Prepared By', '编制人'],
        ['Diperiksa Oleh (Reviewed By)', 'Reviewed By', '审核人'],
        ['Disetujui Oleh (Approved By)', 'Approved By', '批准人'],
        ['Riwayat Approval & Audit Trail', 'Approval History & Audit Trail', '审批记录与审计追踪'],
        ['Prosedur & Panduan Pelaporan Bahaya', 'Hazard Reporting & Management Procedure & Guideline', '隐患报告与管理程序及指南'],
        ['Tingkat Konsekuensi', 'Consequence Level', '后果等级'],
        ['Kesehatan & Keselamatan (K3)', 'Health & Safety (OHS)', '职业健康与安全 (OHS)'],
        ['Dampak Lingkungan', 'Environmental Impact', '环境影响'],
        ['Kerusakan Aset / Biaya', 'Asset Damage / Cost', '资产损失 / 成本'],
        ['Gangguan Operasional', 'Operational Disruption', '运营中断'],
        ['Tingkat Kemungkinan', 'Likelihood Level', '可能性等级'],
        ['Deskripsi Peluang Kejadian', 'Probability Description', '发生概率说明'],
        ['Indikator Frekuensi', 'Frequency Indicator', '频率指标'],
        ['Tingkat Risiko', 'Risk Level', '风险等级'],
        ['Rentang Skor', 'Score Range', '分数范围'],
        ['Kode Prioritas', 'Priority Code', '优先级代码'],
        ['Target SLA (Due Date)', 'Target SLA (Due Date)', '目标完成时限 (SLA)'],
        ['Ketentuan Tindak Lanjut & Eskalasi', 'Action & Escalation Requirements', '整改与升级要求'],
        ['Klasifikasi Dokumen', 'Document Classification', '文档分类'],
        ['Format Nomor Dokumen', 'Document Number Format', '文档编号格式'],
        ['Fungsi & Contoh Dokumen Terkait', 'Function & Related Examples', '用途及相关示例'],
        ['Peran / Jabatan', 'Role / Position', '角色 / 职位'],
        ['Tanggung Jawab dalam Modul Hazard Reporting', 'Responsibilities in Hazard Reporting Module', '隐患报告模块中的职责'],

        ['Laporkan Bahaya Baru', 'Report New Hazard', '报告新隐患'],
        ['Info Bahaya', 'Hazard Info', '隐患信息'],
        ['Lokasi', 'Location', '位置'],
        ['Penilaian Risiko', 'Risk Assessment', '风险评估'],
        ['Pengendalian', 'Controls', '控制措施'],
        ['Informasi Bahaya', 'Hazard Information', '隐患信息'],
        ['Jelaskan bahaya yang ditemukan di area kerja', 'Describe the hazard identified in the workplace', '描述在工作场所发现的安全隐患'],
        ['Dilaporkan Oleh', 'Reported By', '报告人'],
        ['Ketik nama karyawan untuk mencari...', 'Type employee name to search...', '输入员工姓名搜索...'],
        ['JENIS BAHAYA', 'TYPE OF HAZARD', '隐患类型'],
        ['KATEGORI BAHAYA', 'CATEGORY OF HAZARD', '隐患类别'],
        ['SUMBER ENERGI', 'ENERGY SOURCE', '能量来源'],
        ['JENIS SUMBER ENERGI', 'TYPE OF ENERGY SOURCE', '能量来源类型'],
        ['Kondisi Tidak Aman', 'Unsafe Condition', '不安全状态'],
        ['Tindakan Tidak Aman', 'Unsafe Act', '不安全行为'],
        ['Pilih sumber energi...', 'Select energy source...', '选择能量来源...'],
        ['Pilih jenis sumber energi...', 'Select type of energy source...', '选择能量来源类型...'],
        ['Deskripsi Detail', 'Detailed Description', '详细描述'],
        ['Berikan deskripsi detail mengenai bahaya yang diamati...', 'Provide detailed description of the hazard observed...', '请详细描述所观察到的安全隐患...'],
        ['Tanggal Pengamatan', 'Date Observed', '发现日期'],
        ['Lokasi & Zona', 'Location & Zone', '位置与区域'],
        ['Pilih Area / Fasilitas untuk memuat lokasi & koordinat GPS otomatis', 'Select Area / Facility to automatically load locations and GPS coordinates', '选择区域/设施以自动加载位置和 GPS 坐标'],
        ['AREA / FASILITAS', 'AREA / FACILITY', '区域 / 设施'],
        ['LOKASI / ZONA', 'LOCATION / ZONE', '位置 / 区域'],
        ['LOKASI SPESIFIK / DETAIL', 'SPECIFIC / EXACT LOCATION', '具体 / 精确位置'],
        ['DEPARTEMEN PENANGGUNG JAWAB (DIVISI)', 'RESPONSIBLE DEPARTMENT (DIVISION)', '责任部门 (分部)'],
        ['GPS Latitude', 'GPS Latitude', 'GPS 纬度'],
        ['GPS Longitude', 'GPS Longitude', 'GPS 经度'],
        ['Bukti Foto', 'Photo Evidence', '照片证据'],
        ['Klik untuk unggah', 'Click to upload', '点击上传'],
        ['Evaluasi risiko menggunakan matriks kemungkinan × konsekuensi', 'Evaluate the risk using the likelihood × consequence matrix', '使用可能性 × 后果矩阵评估风险'],
        ['Kemungkinan', 'Likelihood', '可能性'],
        ['Konsekuensi', 'Consequence', '后果'],
        ['Pilih...', 'Select...', '请选择...'],
        ['Tingkat Risiko Terhitung', 'Calculated Risk Rating', '计算风险等级'],
        ['PILIH KEMUNGKINAN & KONSEKUENSI', 'SELECT LIKELIHOOD & CONSEQUENCE', '请选择可能性与后果'],
        ['Apakah ini bahaya berulang?', 'Is this a recurring hazard?', '这是否是重复出现的隐患？'],
        ['Ya, bahaya ini pernah diamati sebelumnya', 'Yes, this hazard has been observed before', '是的，该隐患此前曾被发现过'],
        ['Tindakan Segera & Pengendalian', 'Immediate Actions & Controls', '立即措施与控制'],
        ['Catat tindakan yang sudah diambil dan rekomendasi pengendalian', 'Document actions taken and recommended control measures', '记录已采取的措施和建议的控制方案'],
        ['Tindakan Segera yang Diambil', 'Immediate Action Taken', '已采取的立即措施'],
        ['Tindakan segera apa yang telah dilakukan untuk mengatasi bahaya?', 'What immediate actions were taken to address the hazard?', '已采取哪些立即措施来消除隐患？'],
        ['Rekomendasi Pengendalian', 'Recommended Controls', '建议控制措施'],
        ['Rekomendasi tindakan pengendalian untuk menghilangkan atau mengurangi bahaya...', 'Recommended control measures to eliminate or reduce the hazard...', '消除或降低风险的建议控制措施...'],
        ['Hierarki Pengendalian', 'Hierarchy of Controls', '控制层级'],
        ['Pilih jenis pengendalian...', 'Select control type...', '选择控制类型...'],
        ['Target Tanggal Selesai', 'Target Close Date', '目标完成日期'],
        ['Tugaskan Kepada (Otomatis Notifikasi Dashboard, Email & WhatsApp)', 'Assign To (Auto Dashboard Notification, Email & WhatsApp)', '指派给 (自动发送仪表板通知、邮件及 WhatsApp)'],
        ['Ketik nama karyawan dari HRIS untuk ditugaskan...', 'Type employee name from HRIS to assign...', '输入 HRIS 员工姓名进行指派...'],
        ['Sebelumnya', 'Previous', '上一步'],
        ['Batal', 'Cancel', '取消'],
        ['Langkah Berikutnya', 'Next Step', '下一步'],
        ['✓ Kirim Laporan', '✓ Submit Report', '✓ 提交报告'],
        ['Laporan Bahaya Terkirim!', 'Hazard Report Submitted!', '隐患报告已提交！'],
        ['+ Laporkan Bahaya Lain', '+ Report Another Hazard', '+ 报告其他隐患'],
        ['Simpan ke PDF', 'Save to PDF', '保存为 PDF'],
        ['Penyelesaian Bahaya', 'Hazard Completion', '隐患关闭完成'],
        ['DISELESAIKAN OLEH', 'COMPLETED BY', '完成人'],
        ['TANGGAL SELESAI', 'COMPLETED DATE', '完成日期'],
        ['KOMENTAR', 'COMMENTS', '备注说明'],
        ['Komentar penyelesaian...', 'Completion comments...', '完成说明...'],
        ['TUTUP LAPORAN', 'CLOSE RECORD', '关闭记录'],
        ['Tidak (Open — Dapat Diedit)', 'No (Open — Editable)', '否 (未关闭 — 可编辑)'],
        ['Ya (Closed / Selesai)', 'Yes (Closed)', '是 (已关闭)'],
        ['Ketik nama karyawan dari HRIS...', 'Type employee name from HRIS...', '输入 HRIS 员工姓名...'],
        ['Listrik', 'Electrical', '电气'],
        ['Mekanik', 'Mechanical', '机械'],
        ['Gravitasi', 'Gravity', '重力'],
        ['Kimia', 'Chemical', '化学'],
        ['Termal / Api', 'Thermal / Fire', '热能 / 火灾'],
        ['Alat Bergerak', 'Mobile Equipment', '移动设备'],
        ['Tekanan', 'Pressure', '压力'],
        ['Biologis / Ergonomi', 'Biological / Ergonomic', '生物 / 人机工程'],
        ['Radiasi', 'Radiation', '辐射'],
        ['Kebisingan / Fisik', 'Noise / Physical', '噪声 / 物理'],

        ['Beranda', 'Home', '首页'],
        ['Pelaporan Bahaya', 'Hazard Reporting', '隐患报告'],
        ['Laporan Bahaya', 'Hazard Report', '隐患报告'],
        ['Simpan', 'Save', '保存'],
        ['Tutup', 'Close', '关闭'],
        ['Baru', 'New', '新建'],
        ['Bahaya', 'Hazard', '隐患详情'],
        ['Tindakan', 'Actions', '整改措施'],
        ['Lampiran File', 'File Attachments', '附件文档'],
        ['NOMOR BAHAYA (OTOMATIS SAAT SIMPAN)', 'HAZARD NUMBER (GENERATED ON SAVE)', '隐患编号 (保存时自动生成)'],
        ['TANGGAL DILAPORKAN', 'REPORTED DATE', '报告日期'],
        ['DILAPORKAN OLEH', 'REPORTED BY', '报告人'],
        ['PIHAK KETIGA', 'THIRD PARTY PERSON', '第三方人员'],
        ['TANGGAL KEJADIAN BAHAYA', 'HAZARD DATE', '隐患发生日期'],
        ['WAKTU KEJADIAN (FORMAT 24 JAM JJ:MM)', 'HAZARD TIME (HH:MM 24 HOUR FORMAT)', '隐患时间 (24小时制 HH:MM)'],
        ['SUMBER IDENTIFIKASI', 'SOURCE OF IDENTIFICATION', '识别来源'],
        ['LOKASI', 'LOCATION', '位置'],
        ['LOKASI SPESIFIK', 'SPECIFIC LOCATION', '具体位置'],
        ['DESKRIPSI', 'DESCRIPTION', '详细描述'],
        ['TINDAKAN SEGERA YANG DIAMBIL', 'IMMEDIATE ACTIONS TAKEN', '已采取的立即措施'],
        ['SKOR PENILAIAN BAHAYA', 'HAZARD ASSESSMENT SCORE', '隐患评估分数'],
        ['Tautan ke Tabel Risiko', 'Link to Risk Tables', '查看风险矩阵表'],
        ['Konsekuensi', 'Consequence', '后果'],
        ['Kemungkinan', 'Likelihood', '可能性'],
        ['TIDAK SIGNIFIKAN', 'INSIGNIFICANT', '轻微/可忽略'],
        ['RINGAN', 'MINOR', '较轻'],
        ['SEDANG', 'MODERATE', '中等'],
        ['BERAT', 'MAJOR', '重大'],
        ['BENCANA / FATAL', 'CATASTROPHIC', '灾难性'],
        ['HAMPIR PASTI', 'ALMOST CERTAIN', '几乎必然'],
        ['CENDERUNG TERJADI', 'LIKELY (PROBABLE)', '很可能'],
        ['MUNGKIN TERJADI', 'POSSIBLE', '可能'],
        ['KECIL KEMUNGKINAN', 'UNLIKELY', '不太可能'],
        ['SANGAT JARANG', 'RARE', '罕见'],
        ['SUPERVISOR AREA PENANGGUNG JAWAB', 'RESPONSIBLE AREA SUPERVISOR', '责任区域主管'],
        ['ORANG TAMBAHAN YANG DIBERITAHU', 'ADDITIONAL PERSON(S) TO NOTIFY', '额外通知人员'],
        ['Kirim Notifikasi (WA / Email)', 'Send Notification (WA / Email)', '发送通知 (WA / 邮件)'],
        ['Duplikat', 'Duplicate', '复制记录'],
        ['Sematkan', 'Pin', '置顶'],
        ['Catatan Log', 'Log Entries', '操作日志'],
        ['Terbuka (Dapat Diedit)', 'Open (Editable)', '未关闭 (可编辑)'],
        ['Tertutup (Hanya Baca)', 'Closed (Read-Only)', '已关闭 (只读)'],
        ['JENIS TINDAKAN', 'ACTION TYPE', '措施类型'],
        ['JENIS SOLUSI', 'SOLUTION TYPE', '解决方案类型'],
        ['DITUGASKAN KEPADA', 'CURRENTLY ASSIGNED TO', '当前指派给'],
        ['TANGGAL JATUH TEMPO', 'DUE DATE', '截止日期'],
        ['KODE PRIORITAS', 'PRIORITY CODE', '优先级代码'],
        ['JUDUL TINDAKAN', 'ACTION TITLE', '措施标题'],
        ['DESKRIPSI TINDAKAN', 'ACTION DESCRIPTION', '措施描述'],
        ['STATUS PENYELESAIAN', 'COMPLETION STATUS', '完成状态'],
        ['+ Tambah Tindakan', '+ Add Action', '+ 添加措施'],
        ['Ketik nama karyawan untuk mencari (privasi lintas proyek: hasil muncul saat mengetik)', 'Type employee name to search (cross-project privacy: results appear as you type)', '输入员工姓名搜索 (跨项目隐私保护：输入时自动显示)'],
        ['Ketik nama karyawan atau pihak ketiga untuk mencari...', 'Type employee or third-party name to search...', '输入员工或第三方姓名搜索...'],
    ];

    const lookup = { id: new Map(), en: new Map(), zh: new Map() };
    DICT.forEach(([idT, enT, zhT]) => {
        [idT, enT, zhT].forEach(k => {
            const nk = k.replace(/\s+/g, ' ').trim().toLowerCase();
            lookup.id.set(nk, idT);
            lookup.en.set(nk, enT);
            lookup.zh.set(nk, zhT);
        });
    });

    function collectTextNodes(root) {
        const nodes = [];
        const walker = document.createTreeWalker(root, NodeFilter.SHOW_TEXT, {
            acceptNode(node) {
                if (!node.parentElement) return NodeFilter.FILTER_REJECT;
                const tag = node.parentElement.tagName;
                if (['SCRIPT', 'STYLE', 'CODE', 'PRE', 'TEXTAREA'].includes(tag)) return NodeFilter.FILTER_REJECT;
                if (node.parentElement.closest('[data-no-translate="true"]')) return NodeFilter.FILTER_REJECT;
                const txt = node.nodeValue.replace(/\s+/g, ' ').trim();
                if (!txt || txt.length < 2 || /^[\d\s\-–—×.,:/()%#+•·]+$/.test(txt)) return NodeFilter.FILTER_REJECT;
                return NodeFilter.FILTER_ACCEPT;
            }
        });
        let n;
        while ((n = walker.nextNode())) nodes.push(n);
        return nodes;
    }

    async function translateBatchOnline(texts, targetLang) {
        const tl = targetLang === 'zh' ? 'zh-CN' : targetLang;
        const out = new Array(texts.length);
        const missing = [];
        const missingIdx = [];

        texts.forEach((t, i) => {
            const key = tl + '|' + t;
            const hit = cache[key] || sessionStorage.getItem('t360tr_' + key.slice(0, 120));
            if (hit) {
                out[i] = hit;
            } else {
                missing.push(t);
                missingIdx.push(i);
            }
        });

        const CHUNK = 12;
        for (let s = 0; s < missing.length; s += CHUNK) {
            const slice = missing.slice(s, s + CHUNK);
            const sep = ' ||| ';
            const joined = slice.join(sep);
            try {
                const url = 'https://translate.googleapis.com/translate_a/single?client=gtx&sl=auto&tl=' + encodeURIComponent(tl) + '&dt=t&q=' + encodeURIComponent(joined);
                const resp = await fetch(url);
                if (!resp.ok) continue;
                const data = await resp.json();
                const fullTranslated = (data && data[0]) ? data[0].map(p => p[0] || '').join('') : '';
                const parts = fullTranslated.split(/\s*\|\|\|\s*/);
                slice.forEach((orig, j) => {
                    const tr = (parts[j] || orig).trim();
                    const idx = missingIdx[s + j];
                    out[idx] = tr;
                    const key = tl + '|' + orig;
                    cache[key] = tr;
                    try { sessionStorage.setItem('t360tr_' + key.slice(0, 120), tr); } catch (e) {}
                });
            } catch (e) {
            }
        }
        return out;
    }

    function updateButtons(lang) {
        document.querySelectorAll('.lang-btn[data-lang]').forEach(btn => {
            const isAct = btn.getAttribute('data-lang') === lang;
            btn.classList.toggle('active', isAct);
            if (btn.style && btn.style.background !== undefined) {
                btn.style.background = isAct ? '#111827' : 'transparent';
                btn.style.color = isAct ? '#ffffff' : '#334155';
            }
        });
    }

    const origPhMap = new WeakMap();
    let isApplying = false;
    let applySeq = 0;
    let mutTimer = null;

    async function applyLanguage(lang) {
        if (!['id', 'en', 'zh'].includes(lang)) lang = 'id';
        const mySeq = ++applySeq;
        currentLang = lang;
        localStorage.setItem(STORAGE_KEY, lang);
        updateButtons(lang);
        isApplying = true;

        try {
            if (typeof window.onTerasLangChanged === 'function') {
                try { window.onTerasLangChanged(lang); } catch (e) {}
            }

            document.querySelectorAll('input[placeholder], textarea[placeholder]').forEach(el => {
                if (!origPhMap.has(el)) origPhMap.set(el, el.getAttribute('placeholder') || '');
                const origPh = origPhMap.get(el);
                const norm = origPh.replace(/\s+/g, ' ').trim().toLowerCase();
                const hit = lookup[lang].get(norm);
                if (hit) el.setAttribute('placeholder', hit);
                else if (lang === 'en') el.setAttribute('placeholder', origPh);
            });

            const nodes = collectTextNodes(document.body);
            const toOnline = [];
            const toOnlineNodes = [];

            nodes.forEach(node => {
                if (!origMap.has(node)) {
                    origMap.set(node, node.nodeValue);
                }
                const orig = origMap.get(node);
                const norm = orig.replace(/\s+/g, ' ').trim().toLowerCase();
                const dictHit = lookup[lang].get(norm);
                if (dictHit) {
                    const lead = orig.match(/^\s*/)[0];
                    const trail = orig.match(/\s*$/)[0];
                    node.nodeValue = lead + dictHit + trail;
                } else {
                    if (lang === 'en') node.nodeValue = orig;
                    toOnline.push(orig.replace(/\s+/g, ' ').trim());
                    toOnlineNodes.push(node);
                }
            });

            if (toOnline.length > 0 && toOnline.length <= 180) {
                const translated = await translateBatchOnline(toOnline, lang);
                if (mySeq !== applySeq) return;
                toOnlineNodes.forEach((node, i) => {
                    if (translated[i]) {
                        const orig = origMap.get(node) || '';
                        const lead = orig.match(/^\s*/)[0];
                        const trail = orig.match(/\s*$/)[0];
                        node.nodeValue = lead + translated[i] + trail;
                    }
                });
            }
        } finally {
            if (mySeq === applySeq) isApplying = false;
        }
    }

    window.I18nTranslator = {
        setLanguage: applyLanguage,
        getLanguage: () => currentLang,
    };

    document.addEventListener('DOMContentLoaded', () => {
        updateButtons(currentLang);
        applyLanguage(currentLang);
        if (typeof MutationObserver !== 'undefined') {
            new MutationObserver(() => {
                if (isApplying) return;
                clearTimeout(mutTimer);
                mutTimer = setTimeout(() => {
                    if (!isApplying) applyLanguage(currentLang);
                }, 140);
            }).observe(document.body, { childList: true, subtree: true });
        }
    });
})();
