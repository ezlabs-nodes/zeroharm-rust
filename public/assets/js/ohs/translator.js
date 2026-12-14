/**
 * HSE Management System by zeroharm.tech — Instant 3-Language System & Database Translator (Indonesia | English | 中文 Chinese)
 * Translates UI labels, form fields, dropdowns, modals, and dynamic database records.
 */

const I18nTranslator = (() => {
    const STORAGE_KEY = 'zeroharm_hse_lang';
    const isHazardModule = window.location.pathname.indexOf('/modules/hazard') !== -1;
    let savedLang = localStorage.getItem(STORAGE_KEY);
    let currentLang = savedLang || (isHazardModule ? 'en' : 'en');
    if (!['id', 'en', 'zh'].includes(currentLang)) currentLang = 'en';

    const originalTextMap = new WeakMap();
    const originalAttrMap = new WeakMap();
    const originalValMap  = new WeakMap();
    const dbCache = { id: new Map(), en: new Map(), zh: new Map() };
    let observer = null;
    let isApplying = false;
    let dbTranslateTimer = null;

    const PHRASES = [
        ['System Online', 'System Online', '系统在线'],
        ['Search permits, incidents...', 'Search permits, incidents...', '搜索许可证、事故、隐患...'],
        ['Search permits, incidents, hazards...', 'Search permits, incidents, hazards...', '搜索许可证、事故、隐患...'],
        ['Dashboard', 'Dashboard', '仪表板'],
        ['HSE SYSTEM', 'HSE SYSTEM', 'HSE 安全系统'],
        ['KPI & Evaluation', 'KPI & Evaluation', 'KPI 与绩效评估'],
        ['Event Notifications', 'Event Notifications', '事件通报'],
        ['Risk Management', 'Risk Management', '风险管理'],
        ['Inspection Management', 'Inspection Management', '安全检查管理'],
        ['Audit Management', 'Audit Management', '安全审核管理'],
        ['Permit to Work', 'Permit to Work', '作业许可证'],
        ['Hazard Reporting', 'Hazard Reporting', '隐患报告'],
        ['Hazard Report', 'Hazard Report', '隐患报告'],
        ['My Hazards', 'My Hazards', '我的隐患报告'],
        ['My Hazards - HSE Management System by zeroharm.tech', 'My Hazards - HSE Management System by zeroharm.tech', '我的隐患报告 - HSE Management System by zeroharm.tech'],
        ['Training Management', 'Training Management', '培训管理'],
        ['CSMS Portal', 'CSMS Portal', '承包商安全管理 (CSMS)'],
        ['Chemical Management', 'Chemical Management', '化学品管理'],
        ['Environmental Management', 'Environmental Management', '环境管理'],
        ['Emergency Preparedness', 'Emergency Preparedness', '应急准备'],
        ['SUPPORTING', 'SUPPORTING', '支持中心'],
        ['Document Center', 'Document Center', '文档中心'],
        ['Legal & Compliance', 'Legal & Compliance', '法规与合规'],
        ['Safety Calendar', 'Safety Calendar', '安全日历'],
        ['Notification Center', 'Notification Center', '通知中心'],
        ['Data Proyek', 'Project Data', '项目数据'],
        ['SYSTEM & ECOSYSTEM', 'SYSTEM & ECOSYSTEM', '系统与生态'],
        ['Portal HSE Management System by zeroharm.tech Hub', 'HSE Management System by zeroharm.tech Hub Portal', 'HSE Management System by zeroharm.tech 门户中心'],
        ['User Management', 'User Management', '用户管理'],
        ['Settings', 'Settings', '系统设置'],
        ['Notifications', 'Notifications', '通知提醒'],
        ['Mark all as read', 'Mark all as read', '全部标为已读'],
        ['Belum ada notifikasi', 'No notifications yet', '暂无通知'],
        ['No notifications yet', 'No notifications yet', '暂无通知'],
        ['Lihat semua notifikasi', 'View all notifications', '查看全部通知'],
        ['View all notifications', 'View all notifications', '查看全部通知'],
        ['Profil Saya', 'My Profile', '我的个人资料'],
        ['My Profile', 'My Profile', '我的个人资料'],
        ['Help Center', 'Help Center', '帮助中心'],
        ['Dark Mode', 'Dark Mode', '深色模式'],
        ['Light Mode', 'Light Mode', '浅色模式'],
        ['Logout', 'Logout', '退出登录'],
        ['Beranda', 'Home', '首页'],
        ['Home', 'Home', '首页'],
        ['Workspaces', 'Workspaces', '工作区'],
        ['Safety Management', 'Safety Management', '安全管理'],
        ['Checklist', 'Checklist', '检查表'],
        ['Lapor Baru', 'New Report', '新建报告'],
        ['Laporan', 'Reports', '报表'],
        ['Profil', 'Profile', '个人资料'],

        ['All Hazards', 'All Hazards', '全部隐患'],
        ['My Open Hazards', 'My Open Hazards', '我未关闭的隐患'],
        ['Open Hazards', 'Open Hazards', '未关闭隐患'],
        ['Closed Hazards', 'Closed Hazards', '已关闭隐患'],
        ['Open Hazards at My Site', 'Open Hazards at My Site', '本现场未关闭隐患'],
        ['My Subordinates Open Hazards', 'My Subordinates Open Hazards', '下属未关闭隐患'],
        ['Quick Filter', 'Quick Filter', '快速筛选'],
        ['New', 'New', '新建'],
        ['+ New', '+ New', '+ 新建'],
        ['Save', 'Save', '保存'],
        ['Close', 'Close', '关闭'],
        ['Cancel', 'Cancel', '取消'],
        ['OK', 'OK', '确定'],
        ['Apply', 'Apply', '应用'],
        ['Reset', 'Reset', '重置'],
        ['Filter', 'Filter', '筛选'],
        ['Duplicate', 'Duplicate', '复制'],
        ['Pin', 'Pin', '固定'],
        ['Save to PDF', 'Save to PDF', '导出 PDF'],
        ['Log Entries', 'Log Entries', '日志记录'],
        ['Add/Remove Columns', 'Add/Remove Columns', '添加/移除列'],
        ['Sort Multiple Columns', 'Sort Multiple Columns', '多列排序'],
        ['Hazard Report Terbanyak', 'Top Hazard Reporters', '隐患上报排行榜'],
        ['Top Hazard Reporters', 'Top Hazard Reporters', '隐患上报排行榜'],
        ['Hazard Report Terbanyak (Berdasarkan Pelapor)', 'Top Hazard Reporters (By Reporter)', '隐患上报排行榜（按报告人）'],
        ['Top Hazard Reporters (By Reporter)', 'Top Hazard Reporters (By Reporter)', '隐患上报排行榜（按报告人）'],
        ['Advanced Filter', 'Advanced Filter', '高级筛选'],
        ['Advanced View', 'Advanced View', '高级视图'],
        ['Export Data', 'Export Data', '导出数据'],
        ['Selected Fields', 'Selected Fields', '已选字段'],
        ['Available Fields', 'Available Fields', '可选字段'],
        ['Reported Date', 'Reported Date', '报告日期'],
        ['REPORTED DATE', 'REPORTED DATE', '报告日期'],
        ['Hazard Number', 'Hazard Number', '隐患编号'],
        ['HAZARD NUMBER', 'HAZARD NUMBER', '隐患编号'],
        ['Area', 'Area', '区域'],
        ['AREA', 'AREA', '区域'],
        ['Area / Proyek', 'Area / Project', '区域 / 项目'],
        ['Area / Project', 'Area / Project', '区域 / 项目'],
        ['All Areas', 'All Areas', '全部区域'],
        ['Description', 'Description', '隐患描述'],
        ['DESCRIPTION', 'DESCRIPTION', '隐患描述'],
        ['Risk Score', 'Risk Score', '风险评分'],
        ['RISK SCORE', 'RISK SCORE', '风险评分'],
        ['All Risks', 'All Risks', '全部风险'],
        ['Status', 'Status', '状态'],
        ['STATUS', 'STATUS', '状态'],
        ['All Status', 'All Status', '全部状态'],
        ['Reported By', 'Reported By', '报告人'],
        ['REPORTED BY', 'REPORTED BY', '报告人'],
        ['Responsible Supervisor', 'Responsible Supervisor', '责任主管'],
        ['RESPONSIBLE SUPERVISOR', 'RESPONSIBLE SUPERVISOR', '责任主管'],
        ['Specific Location', 'Specific Location', '具体位置'],
        ['SPECIFIC LOCATION', 'SPECIFIC LOCATION', '具体位置'],
        ['Type of Hazard', 'Type of Hazard', '隐患类型'],
        ['TYPE OF HAZARD', 'TYPE OF HAZARD', '隐患类型'],
        ['Energy Source', 'Energy Source', '能量源'],
        ['ENERGY SOURCE', 'ENERGY SOURCE', '能量源'],
        ['Rentang Tanggal', 'Date Range', '日期范围'],
        ['Date Range', 'Date Range', '日期范围'],
        ['Open', 'Open', '未关闭'],
        ['Closed', 'Closed', '已关闭'],
        ['Open (Editable)', 'Open (Editable)', '未关闭（可编辑）'],
        ['Closed (Read-Only)', 'Closed (Read-Only)', '已关闭（只读）'],
        ['Low', 'Low', '低风险'],
        ['Medium', 'Medium', '中风险'],
        ['High', 'High', '高风险'],
        ['Extreme', 'Extreme', '极高风险'],
        ['1 - Low', '1 - Low', '1 - 低风险'],
        ['2 - Low', '2 - Low', '2 - 低风险'],
        ['3 - Low', '3 - Low', '3 - 低风险'],
        ['4 - Low', '4 - Low', '4 - 低风险'],
        ['5 - Low', '5 - Low', '5 - 低风险'],
        ['6 - Low', '6 - Low', '6 - 低风险'],
        ['7 - Medium', '7 - Medium', '7 - 中风险'],
        ['8 - Medium', '8 - Medium', '8 - 中风险'],
        ['9 - Medium', '9 - Medium', '9 - 中风险'],
        ['10 - Medium', '10 - Medium', '10 - 中风险'],
        ['11 - Medium', '11 - Medium', '11 - 中风险'],
        ['12 - Medium', '12 - Medium', '12 - 中风险'],
        ['13 - High', '13 - High', '13 - 高风险'],
        ['14 - High', '14 - High', '14 - 高风险'],
        ['15 - High', '15 - High', '15 - 高风险'],
        ['16 - High', '16 - High', '16 - 高风险'],
        ['17 - High', '17 - High', '17 - 高风险'],
        ['18 - High', '18 - High', '18 - 高风险'],
        ['19 - High', '19 - High', '19 - 高风险'],
        ['20 - Extreme', '20 - Extreme', '20 - 极高风险'],
        ['21 - Extreme', '21 - Extreme', '21 - 极高风险'],
        ['22 - Extreme', '22 - Extreme', '22 - 极高风险'],
        ['23 - Extreme', '23 - Extreme', '23 - 极高风险'],
        ['24 - Extreme', '24 - Extreme', '24 - 极高风险'],
        ['25 - Extreme', '25 - Extreme', '25 - 极高风险'],
        ['Link to Risk Tables', 'Link to Risk Tables', '查看风险评估矩阵表'],
        ['Consequence', 'Consequence', '后果严重度'],
        ['Likelihood', 'Likelihood', '发生可能性'],
        ['INSIGNIFICANT', 'INSIGNIFICANT', '微不足道 (INSIGNIFICANT)'],
        ['MINOR', 'MINOR', '轻微 (MINOR)'],
        ['MODERATE', 'MODERATE', '中等 (MODERATE)'],
        ['MAJOR', 'MAJOR', '重大 (MAJOR)'],
        ['CATASTROPHIC', 'CATASTROPHIC', '灾难性 (CATASTROPHIC)'],
        ['ALMOST CERTAIN', 'ALMOST CERTAIN', '几乎肯定 (ALMOST CERTAIN)'],
        ['LIKELY (PROBABLE)', 'LIKELY (PROBABLE)', '很可能 (LIKELY)'],
        ['POSSIBLE', 'POSSIBLE', '可能 (POSSIBLE)'],
        ['UNLIKELY', 'UNLIKELY', '不太可能 (UNLIKELY)'],
        ['RARE', 'RARE', '罕见 (RARE)'],
        ['RESULT', 'RESULT', '评估结果'],
        ['Clear Result', 'Clear Result', '重置结果'],
        ['Reported Date (Newest First)', 'Reported Date (Newest First)', '报告日期（最新优先）'],
        ['Reported Date (Oldest First)', 'Reported Date (Oldest First)', '报告日期（最早优先）'],
        ['Risk Score (Extreme → Low)', 'Risk Score (Extreme → Low)', '风险评分（极高 → 低）'],
        ['Status (Open → Closed)', 'Status (Open → Closed)', '状态（未关闭 → 已关闭）'],
        ['Bulan', 'Month', '月份'],
        ['Month', 'Month', '月份'],
        ['Semua Bulan', 'All Months', '全部月份'],
        ['All Months', 'All Months', '全部月份'],
        ['Tahun', 'Year', '年份'],
        ['Year', 'Year', '年份'],
        ['Semua Tahun', 'All Years', '全部年份'],
        ['All Years', 'All Years', '全部年份'],
        ['Dari Tanggal s/d Sampai Tanggal (mis. 1–30)', 'From Date to To Date (e.g., 1–30)', '起止日期范围（如 1–30 日）'],
        ['From Date to To Date (e.g., 1–30)', 'From Date to To Date (e.g., 1–30)', '起止日期范围（如 1–30 日）'],
        ['Sortir', 'Filter', '筛选'],
        ['Nama Pelapor', 'Reported By', '报告人姓名'],
        ['Total Hazard', 'Total Hazards', '隐患总数'],
        ['Total Hazards', 'Total Hazards', '隐患总数'],
        ['High/Extreme', 'High/Extreme', '高/极高风险'],
        ['Aksi', 'Action', '操作'],
        ['Action', 'Action', '操作'],
        ['Lihat Hazard', 'View Hazards', '查看隐患'],
        ['View Hazards', 'View Hazards', '查看隐患'],
        ['Tidak ada data pelapor pada periode tanggal ini.', 'No reporter records found for this date range.', '该日期范围内暂无报告人记录。'],
        ['No reporter records found for this date range.', 'No reporter records found for this date range.', '该日期范围内暂无报告人记录。'],

        ['Hazard', 'Hazard', '隐患详情'],
        ['Hazard Completion', 'Hazard Completion', '隐患闭环'],
        ['Actions', 'Actions', '整改措施'],
        ['File Attachments', 'File Attachments', '附件文件'],
        ['HAZARD NUMBER (GENERATED ON SAVE)', 'HAZARD NUMBER (GENERATED ON SAVE)', '隐患编号（保存时自动生成）'],
        ['REPORTED DATE *', 'REPORTED DATE *', '报告日期 *'],
        ['REPORTED BY *', 'REPORTED BY *', '报告人 *'],
        ['THIRD PARTY PERSON', 'THIRD PARTY PERSON', '第三方人员'],
        ['HAZARD DATE *', 'HAZARD DATE *', '隐患发现日期 *'],
        ['HAZARD TIME (HH:MM 24 HOUR FORMAT) *', 'HAZARD TIME (HH:MM 24 HOUR FORMAT) *', '发现时间（24小时制 HH:MM）*'],
        ['TYPE OF HAZARD *', 'TYPE OF HAZARD *', '隐患类型 *'],
        ['CATEGORY OF HAZARD *', 'CATEGORY OF HAZARD *', '隐患类别 *'],
        ['ENERGY SOURCE *', 'ENERGY SOURCE *', '能量源 *'],
        ['TYPE OF ENERGY SOURCE *', 'TYPE OF ENERGY SOURCE *', '能量源具体类型 *'],
        ['SOURCE OF IDENTIFICATION *', 'SOURCE OF IDENTIFICATION *', '识别来源 *'],
        ['AREA / FACILITY *', 'AREA / FACILITY *', '所属区域 / 设施 *'],
        ['LOCATION *', 'LOCATION *', '地点 *'],
        ['SPECIFIC LOCATION', 'SPECIFIC LOCATION', '具体位置'],
        ['RESPONSIBLE DEPARTMENT *', 'RESPONSIBLE DEPARTMENT *', '责任部门 *'],
        ['HAZARD ASSESSMENT SCORE *', 'HAZARD ASSESSMENT SCORE *', '风险评估得分 *'],
        ['DESCRIPTION *', 'DESCRIPTION *', '隐患详细描述 *'],
        ['IMMEDIATE ACTIONS TAKEN', 'IMMEDIATE ACTIONS TAKEN', '已采取的即时措施'],
        ['RESPONSIBLE AREA SUPERVISOR *', 'RESPONSIBLE AREA SUPERVISOR *', '责任区域主管 *'],
        ['ADDITIONAL PERSON(S) TO NOTIFY', 'ADDITIONAL PERSON(S) TO NOTIFY', '其他需通知人员'],
        ['COMPLETED BY', 'COMPLETED BY', '完成人'],
        ['COMPLETED DATE', 'COMPLETED DATE', '完成日期'],
        ['COMMENTS', 'COMMENTS', '备注说明'],
        ['CLOSE RECORD', 'CLOSE RECORD', '关闭记录'],
        ['No (Open — Editable)', 'No (Open — Editable)', '否（未关闭 — 可继续编辑）'],
        ['Yes (Closed — Lock Record)', 'Yes (Closed — Lock Record)', '是（已关闭 — 锁定记录）'],
        ['No (Open — Masih Bisa Diedit)', 'No (Open — Editable)', '否（未关闭 — 可继续编辑）'],
        ['Yes (Closed — Kunci Laporan)', 'Yes (Closed — Lock Record)', '是（已关闭 — 锁定记录）'],
        ['Hazard > Actions', 'Hazard > Actions', '隐患 > 整改措施'],
        ['Add Action', 'Add Action', '添加措施'],
        ['Remove', 'Remove', '移除'],
        ['ACTION NUMBER (GENERATED ON SAVE)', 'ACTION NUMBER (GENERATED ON SAVE)', '措施编号（保存时自动生成）'],
        ['ACTION SOURCE (SYSTEM GENERATED)', 'ACTION SOURCE (SYSTEM GENERATED)', '措施来源（系统生成）'],
        ['ASSIGNED BY *', 'ASSIGNED BY *', '指派人 *'],
        ['DATE RAISED', 'DATE RAISED', '创建日期'],
        ['ACTION TYPE *', 'ACTION TYPE *', '措施类型 *'],
        ['SOLUTION TYPE *', 'SOLUTION TYPE *', '解决方案类型 *'],
        ['CURRENTLY ASSIGNED TO *', 'CURRENTLY ASSIGNED TO *', '当前责任人 *'],
        ['DUE DATE *', 'DUE DATE *', '截止日期 *'],
        ['SECONDARY ASSIGNED TO', 'SECONDARY ASSIGNED TO', '次要责任人'],
        ['PRIORITY CODE *', 'PRIORITY CODE *', '优先级代码 *'],
        ['A — Must be closed within 1 Day', 'A — Must be closed within 1 Day', 'A — 必须在 1 天内关闭'],
        ['B — Must be closed within 7 Days', 'B — Must be closed within 7 Days', 'B — 必须在 7 天内关闭'],
        ['C — Must be closed within 2 Months', 'C — Must be closed within 2 Months', 'C — 必须在 2 个月内关闭'],
        ['A — Segera Closed dalam 1 Hari', 'A — Must be closed within 1 Day', 'A — 必须在 1 天内关闭'],
        ['B — Harus Closed dalam 7 Hari', 'B — Must be closed within 7 Days', 'B — 必须在 7 天内关闭'],
        ['C — Closed dalam 2 Bulan', 'C — Must be closed within 2 Months', 'C — 必须在 2 个月内关闭'],
        ['ACTION RELATE TO *', 'ACTION RELATE TO *', '措施关联领域 *'],
        ['ACTION TITLE *', 'ACTION TITLE *', '措施标题 *'],
        ['ACTION DESCRIPTION', 'ACTION DESCRIPTION', '措施描述'],
        ['REASON FOR ACTION *', 'REASON FOR ACTION *', '采取措施原因 *'],
        ['UNSAFE FINDING', 'UNSAFE FINDING', '不安全发现项'],
        ['HIERARCHY CONTROL *', 'HIERARCHY CONTROL *', '控制层级 *'],
        ['FINDING TYPE *', 'FINDING TYPE *', '发现项类型 *'],
        ['Action Completion & Effectiveness Review', 'Action Completion & Effectiveness Review', '措施完成情况与有效性评审'],
        ['COMPLETION STATUS', 'COMPLETION STATUS', '完成状态'],
        ['COMPLETED BY (HRIS)', 'COMPLETED BY (HRIS)', '完成人 (HRIS)'],
        ['COMPLETION DATE', 'COMPLETION DATE', '完成日期'],
        ['COMPLETION COMMENTS', 'COMPLETION COMMENTS', '完成说明'],
        ['REOPEN ACTION', 'REOPEN ACTION', '重新打开措施'],
        ['REVIEWED BY (HRIS)', 'REVIEWED BY (HRIS)', '评审人 (HRIS)'],
        ['DATE REVIEWED', 'DATE REVIEWED', '评审日期'],
        ['REVIEW COMMENTS', 'REVIEW COMMENTS', '评审意见'],
        ['Attach Evidence Photo or Document', 'Attach Evidence Photo or Document', '上传现场证据照片或文档'],
        ['Supported formats: JPG, PNG, WEBP, PDF (Max 10MB)', 'Supported formats: JPG, PNG, WEBP, PDF (Max 10MB)', '支持格式：JPG、PNG、WEBP、PDF（最大 10MB）'],
        ['View File', 'View File', '查看文件'],
        ['Additional Person(s) to Notify', 'Additional Person(s) to Notify', '其他需通知人员'],
        ['Click on the required item then click OK to complete your selection. Selected persons will receive direct Email & HSE Management System by zeroharm.tech In-App Notifications.',
         'Click on the required item then click OK to complete your selection. Selected persons will receive direct Email & HSE Management System by zeroharm.tech In-App Notifications.',
         '点击需要通知的人员并按“确定”完成选择。所选人员将直接收到邮件与 HSE Management System by zeroharm.tech 应用内通知。'],
        ['Clear All', 'Clear All', '清除全部'],
        ['NAME', 'NAME', '姓名'],
        ['AREA / PROJECT', 'AREA / PROJECT', '区域 / 项目'],
        ['PROJECT BADGE ID', 'PROJECT BADGE ID', '项目工牌号'],
        ['EMAIL', 'EMAIL', '电子邮箱'],
        ['Full List', 'Full List', '全部列表'],
        ['Selected Items Only', 'Selected Items Only', '仅显示已选'],
        ['Type employee name to search (cross-project privacy: results appear as you type)...',
         'Type employee name to search (cross-project privacy: results appear as you type)...',
         '输入员工姓名进行搜索（跨项目隐私保护：输入后显示结果）...'],
        ['Type Area Supervisor name from HRIS...', 'Type Area Supervisor name from HRIS...', '从 HRIS 输入区域主管姓名...'],
        ['Click to select employees for Email & In-App notifications...', 'Click to select employees for Email & In-App notifications...', '点击选择需接收邮件和应用内通知的员工...'],
        ['Type employee name from HRIS...', 'Type employee name from HRIS...', '从 HRIS 输入员工姓名...'],
        ['Type assigned person name from HRIS...', 'Type assigned person name from HRIS...', '从 HRIS 输入责任人姓名...'],
        ['Type secondary assigned person name from HRIS...', 'Type secondary assigned person name from HRIS...', '从 HRIS 输入次要责任人姓名...'],
        ['Type reviewer name from HRIS...', 'Type reviewer name from HRIS...', '从 HRIS 输入评审人姓名...'],
        ['Type a name or area in the search fields above to find employees...',
         'Type a name or area in the search fields above to find employees...',
         '在上方搜索框中输入姓名或区域以查找员工...'],

        ['Unsafe Condition', 'Unsafe Condition', '不安全状态'],
        ['Unsafe Act', 'Unsafe Act', '不安全行为'],
        ['Failure to secure', 'Failure to secure', '未妥善固定/防护'],
        ['Exposed moving parts', 'Exposed moving parts', '暴露的运动部件'],
        ['General Inspection', 'General Inspection', '常规检查'],
        ['Pre Use Inspection', 'Pre Use Inspection', '班前设备检查'],
        ['Preshift Workplace Inspection', 'Preshift Workplace Inspection', '班前工作场所检查'],
        ['Safe Check', 'Safe Check', '安全核查'],
        ['Talking Safety', 'Talking Safety', '安全交底/班前会'],
        ['Unsecure property, tool.', 'Unsecure property, tool.', '未固定的财产或工具'],
        ['Walkthrough', 'Walkthrough', '现场巡检'],
        ['Electrical', 'Electrical', '电气'],
        ['Mechanical', 'Mechanical', '机械'],
        ['Gravity', 'Gravity', '重力/高处坠落'],
        ['Chemical', 'Chemical', '化学品'],
        ['Fire', 'Fire', '火灾/高温'],
        ['Mobile Equipment', 'Mobile Equipment', '移动重型设备'],
        ['Pressure', 'Pressure', '压力'],
        ['Thermal', 'Thermal', '热能'],
        ['Physical', 'Physical', '物理环境'],
        ['Body mechanics', 'Body mechanics', '人体工学'],
        ['Biological', 'Biological', '生物因素'],
        ['Radiation', 'Radiation', '辐射'],
        ['Communication', 'Communication', '沟通协调'],
        ['Project Economics/ Management', 'Project Economics/ Management', '项目经济/管理'],
        ['Flood', 'Flood', '水灾/洪涝'],
        ['Psycho-social', 'Psycho-social', '心理与社会因素'],
        ['Corrective', 'Corrective', '纠正措施'],
        ['Preventive', 'Preventive', '预防措施'],
        ['Permanent', 'Permanent', '永久措施'],
        ['Temporary', 'Temporary', '临时措施'],
        ['Safety', 'Safety', '安全 (Safety)'],
        ['Environment', 'Environment', '环境 (Environment)'],
        ['ISO', 'ISO', 'ISO 体系'],
        ['Health', 'Health', '职业健康 (Health)'],
        ['Quality', 'Quality', '质量 (Quality)'],
        ['Operation', 'Operation', '生产运营 (Operation)'],
        ['Elimination', 'Elimination', '消除 (Elimination)'],
        ['Substitution', 'Substitution', '替代 (Substitution)'],
        ['Engineering Controls', 'Engineering Controls', '工程控制 (Engineering)'],
        ['Administrative Controls', 'Administrative Controls', '管理控制 (Administrative)'],
        ['PPE', 'PPE', '个人防护用品 (PPE)'],
        ['Key / Critical', 'Key / Critical', '关键 / 重要发现项'],
        ['Additional', 'Additional', '附加发现项'],
        ['In Progress', 'In Progress', '处理中'],
        ['Completed', 'Completed', '已完成'],
        ['Access / Roadway', 'Access / Roadway', '通道 / 道路'],
        ['Access/jalan', 'Access / Roadway', '通道 / 道路'],
        ['Air Quality Management', 'Air Quality Management', '空气质量管理'],
        ['Air Quality Management / Pengelolaan kualitas udara', 'Air Quality Management', '空气质量管理'],
        ['Biodiversity Management', 'Biodiversity Management', '生物多样性管理'],
        ['Biodiversity Management / Penanganan keaneka ragaman hayati', 'Biodiversity Management', '生物多样性管理'],
        ['Chemical / Hazardous Material', 'Chemical / Hazardous Material', '化学品 / 危险物质'],
        ['Chemical/ Bahan Kimia', 'Chemical / Hazardous Material', '化学品 / 危险物质'],
        ['Closure & Reclamation Planning', 'Closure & Reclamation Planning', '闭矿与复垦规划'],
        ['Closure & Reclamation Planning / Perencanaan Penutupan & Reklamasi', 'Closure & Reclamation Planning', '闭矿与复垦规划'],
        ['Electrical / Power System', 'Electrical / Power System', '电气 / 电力系统'],
        ['Electrical/ Kelistrikan', 'Electrical / Power System', '电气 / 电力系统'],
        ['Energy Management', 'Energy Management', '能源管理'],
        ['Fall Protection', 'Fall Protection', '防坠落保护'],
        ['Fall protection/pelindung jatuh', 'Fall Protection', '防坠落保护'],
        ['Fire Protection', 'Fire Protection', '消防安全防护'],
        ['Fire protection/Pelindung kebakaran', 'Fire Protection', '消防安全防护'],
        ['Food Safety & Hygiene', 'Food Safety & Hygiene', '食品安全与卫生'],
        ['Hand Tools', 'Hand Tools', '手动工具'],
        ['Hand Tools/ Perkakas Tangan', 'Hand Tools', '手动工具'],
        ['Health Performance', 'Health Performance', '职业健康绩效'],
        ['Housekeeping', 'Housekeeping', '现场整洁与5S (Housekeeping)'],
        ['House keeping/kebersihan/penataan', 'Housekeeping', '现场整洁与5S (Housekeeping)'],
        ['Hydrocarbon Management', 'Hydrocarbon Management', '碳氢化合物/油品管理'],
        ['Ladder / Working Platform', 'Ladder / Working Platform', '梯子 / 作业平台'],
        ['Ladder/platform/tangga/lantai kerja', 'Ladder / Working Platform', '梯子 / 作业平台'],
        ['Machine / Equipment', 'Machine / Equipment', '机械设备'],
        ['Machine/ Mesin', 'Machine / Equipment', '机械设备'],
        ['Mobile Equipment / Heavy Duty', 'Mobile Equipment / Heavy Duty', '移动重型机械'],
        ['Mobile Equipment/ Alat Berat', 'Mobile Equipment / Heavy Duty', '移动重型机械'],
        ['Personal Protective Equipment (PPE)', 'Personal Protective Equipment (PPE)', '个人防护装备 (PPE)'],
        ['Personal Protective Equipment / APD', 'Personal Protective Equipment (PPE)', '个人防护装备 (PPE)'],
        ['Structural Integrity', 'Structural Integrity', '结构完整性'],
        ['Structural Integrity / Konstruksi', 'Structural Integrity', '结构完整性'],
        ['Water Management', 'Water Management', '水资源管理'],
        ['Water Management / Pengelolaan Air', 'Water Management', '水资源管理'],

        ['📝 Report New Hazard', '📝 Report New Hazard', '📝 上报新隐患'],
        ['Hazard Info', 'Hazard Info', '隐患信息'],
        ['Location', 'Location', '位置区域'],
        ['Risk Assessment', 'Risk Assessment', '风险评估'],
        ['Controls', 'Controls', '控制措施'],
        ['Hazard Information', 'Hazard Information', '隐患基本信息'],
        ['Describe the hazard identified in the workplace', 'Describe the hazard identified in the workplace', '描述在工作场所发现的安全隐患'],
        ['Type employee name to search...', 'Type employee name to search...', '输入员工姓名进行搜索...'],
        ['Hazard Title', 'Hazard Title', '隐患标题'],
        ['Brief description of the hazard', 'Brief description of the hazard', '简要描述安全隐患'],
        ['Category', 'Category', '隐患类别'],
        ['Select category...', 'Select category...', '选择类别...'],
        ['Detailed Description', 'Detailed Description', '详细描述'],
        ['Provide detailed description of the hazard observed...', 'Provide detailed description of the hazard observed...', '详细描述现场观察到的安全隐患情况...'],
        ['Date Observed', 'Date Observed', '发现时间'],
        ['Location & Zone', 'Location & Zone', '位置与区域'],
        ['Specify the exact location where the hazard was identified', 'Specify the exact location where the hazard was identified', '指明发现隐患的确切区域和位置'],
        ['Zone Type', 'Zone Type', '区域类型'],
        ['Select zone...', 'Select zone...', '选择区域...'],
        ['Exact Location', 'Exact Location', '具体位置'],
        ['GPS Latitude', 'GPS Latitude', 'GPS 纬度'],
        ['GPS Longitude', 'GPS Longitude', 'GPS 经度'],
        ['Photo Evidence', 'Photo Evidence', '现场照片证据'],
        ['Foto Bukti', 'Photo Evidence', '现场照片证据'],
        ['Click to upload', 'Click to upload', '点击上传照片'],
        ['Evaluate the risk using the likelihood × consequence matrix', 'Evaluate the risk using the likelihood × consequence matrix', '使用“可能性 × 后果”矩阵评估风险等级'],
        ['Likelihood', 'Likelihood', '发生可能性'],
        ['Consequence', 'Consequence', '后果严重度'],
        ['Select...', 'Select...', '请选择...'],
        ['Calculated Risk Rating', 'Calculated Risk Rating', '计算得出的风险等级'],
        ['SELECT LIKELIHOOD & CONSEQUENCE', 'SELECT LIKELIHOOD & CONSEQUENCE', '请选择发生可能性与后果严重度'],
        ['Is this a recurring hazard?', 'Is this a recurring hazard?', '这是重复发生的隐患吗？'],
        ['Yes, this hazard has been observed before', 'Yes, this hazard has been observed before', '是的，该隐患此前曾出现过'],
        ['Immediate Actions & Controls', 'Immediate Actions & Controls', '即时措施与控制方案'],
        ['Document actions taken and recommended control measures', 'Document actions taken and recommended control measures', '记录已采取的即时行动及建议的控制措施'],
        ['Immediate Action Taken', 'Immediate Action Taken', '已采取的即时措施'],
        ['What immediate actions were taken to address the hazard?', 'What immediate actions were taken to address the hazard?', '已采取了哪些直接措施来控制该隐患？'],
        ['Recommended Controls', 'Recommended Controls', '建议的控制措施'],
        ['Recommended control measures to eliminate or reduce the hazard...', 'Recommended control measures to eliminate or reduce the hazard...', '为消除或降低该隐患建议采取的控制措施...'],
        ['Hierarchy of Controls', 'Hierarchy of Controls', '控制措施层级'],
        ['Select control type...', 'Select control type...', '选择控制类型...'],
        ['Target Close Date', 'Target Close Date', '目标关闭日期'],
        ['Assign To', 'Assign To', '指派给'],
        ['Type employee name from HRIS to assign...', 'Type employee name from HRIS to assign...', '从 HRIS 输入员工姓名以指派...'],
        ['Previous', 'Previous', '上一步'],
        ['Next Step', 'Next Step', '下一步'],
        ['Refractory Repair and Maintenance Services', 'Refractory Repair and Maintenance Services', '耐火材料维修与维护服务部'],
        ['Refractory Smelter Maintenance', 'Refractory Repair and Maintenance Services', '耐火材料维修与维护服务部'],
        ['✓ Submit Report', '✓ Submit Report', '✓ 提交隐患报告'],
        ['Hazard Report Submitted!', 'Hazard Report Submitted!', '隐患报告已成功提交！'],
        ['+ Report Another Hazard', '+ Report Another Hazard', '+ 继续上报其他隐患']
    ];

    const lookupExact = new Map();
    PHRASES.forEach(([id, en, zh]) => {
        const entry = { id, en, zh };
        lookupExact.set(id.trim().toLowerCase(), entry);
        lookupExact.set(en.trim().toLowerCase(), entry);
        lookupExact.set(zh.trim().toLowerCase(), entry);
    });

    function translateString(rawText, lang) {
        if (!rawText || typeof rawText !== 'string') return rawText;
        const trimmed = rawText.trim();
        if (!trimmed || trimmed.length < 2) return rawText;

        const exact = lookupExact.get(trimmed.toLowerCase());
        if (exact && exact[lang]) {
            return rawText.replace(trimmed, exact[lang]);
        }

        const viewCntMatch = trimmed.match(/^(.+?)\s*\(([\d,.]+)\)$/);
        if (viewCntMatch) {
            const inner = lookupExact.get(viewCntMatch[1].trim().toLowerCase());
            if (inner && inner[lang]) {
                return rawText.replace(trimmed, `${inner[lang]} (${viewCntMatch[2]})`);
            }
        }

        const actionNumMatch = trimmed.match(/^Action\s*#(\d+)$/i);
        if (actionNumMatch) {
            if (lang === 'id') return `Tindakan #${actionNumMatch[1]}`;
            if (lang === 'zh') return `整改措施 #${actionNumMatch[1]}`;
            return `Action #${actionNumMatch[1]}`;
        }

        const dtInfo = trimmed.match(/^Showing\s+([\d,.]+)\s+to\s+([\d,.]+)\s+of\s+([\d,.]+)\s+entries$/i);
        if (dtInfo) {
            if (lang === 'id') return `Menampilkan ${dtInfo[1]} s/d ${dtInfo[2]} dari ${dtInfo[3]} data`;
            if (lang === 'zh') return `显示第 ${dtInfo[1]} 至 ${dtInfo[2]} 项结果，共 ${dtInfo[3]} 项`;
            return trimmed;
        }

        if (dbCache[lang] && dbCache[lang].has(trimmed)) {
            return rawText.replace(trimmed, dbCache[lang].get(trimmed));
        }

        return rawText;
    }

    function translateNodeTree(root, lang) {
        if (!root) return;
        const walker = document.createTreeWalker(root, NodeFilter.SHOW_TEXT, {
            acceptNode(node) {
                const parent = node.parentElement;
                if (!parent) return NodeFilter.FILTER_REJECT;
                const tag = parent.tagName;
                if (tag === 'SCRIPT' || tag === 'STYLE' || tag === 'NOSCRIPT' || tag === 'CODE') {
                    return NodeFilter.FILTER_REJECT;
                }
                if (parent.closest('[data-no-translate="true"]')) {
                    return NodeFilter.FILTER_REJECT;
                }
                if (!node.nodeValue || !node.nodeValue.trim()) {
                    return NodeFilter.FILTER_REJECT;
                }
                return NodeFilter.FILTER_ACCEPT;
            }
        });

        let node;
        while ((node = walker.nextNode())) {
            if (!originalTextMap.has(node)) {
                originalTextMap.set(node, node.nodeValue);
            }
            const baseText = originalTextMap.get(node);
            const translated = translateString(baseText, lang);
            if (node.nodeValue !== translated) {
                node.nodeValue = translated;
            }
        }

        if (root.querySelectorAll) {
            root.querySelectorAll('input[placeholder], textarea[placeholder]').forEach(el => {
                if (el.closest('[data-no-translate="true"]')) return;
                if (!originalAttrMap.has(el)) {
                    originalAttrMap.set(el, el.getAttribute('placeholder') || '');
                }
                const origPh = originalAttrMap.get(el);
                const trPh = translateString(origPh, lang);
                if (el.getAttribute('placeholder') !== trPh) {
                    el.setAttribute('placeholder', trPh);
                }
            });
        }
    }

    function translateDynamicDatabaseContent(lang) {
        clearTimeout(dbTranslateTimer);
        dbTranslateTimer = setTimeout(() => {
            const dbNodes = [];
            const textsToFetch = [];

            document.querySelectorAll('.col-desc, .col-area, .col-specloc, .col-type, .col-energy, [data-db-translate="true"]').forEach(el => {
                const walker = document.createTreeWalker(el, NodeFilter.SHOW_TEXT, null);
                let n;
                while ((n = walker.nextNode())) {
                    const orig = originalTextMap.get(n) || n.nodeValue;
                    if (!originalTextMap.has(n)) originalTextMap.set(n, orig);
                    const clean = orig.trim();
                    if (!clean || clean === '-' || clean.length < 3 || /^HZ-\d+$/i.test(clean)) continue;
                    if (lookupExact.has(clean.toLowerCase())) continue;

                    if (dbCache[lang] && dbCache[lang].has(clean)) {
                        const cached = dbCache[lang].get(clean);
                        if (n.nodeValue !== cached) n.nodeValue = orig.replace(clean, cached);
                    } else {
                        dbNodes.push({ type: 'text', node: n, orig, clean });
                        if (!textsToFetch.includes(clean)) textsToFetch.push(clean);
                    }
                }
            });

            document.querySelectorAll('#hazardDescription, #immediateActionsTaken, [name*="[action_title]"], [name*="[action_description]"], [name="completion_comments"]').forEach(inp => {
                if (!originalValMap.has(inp)) {
                    originalValMap.set(inp, inp.value);
                }
                const origVal = originalValMap.get(inp) || inp.value;
                const clean = origVal.trim();
                if (!clean || clean === '-' || clean.length < 3) return;

                if (dbCache[lang] && dbCache[lang].has(clean)) {
                    inp.value = dbCache[lang].get(clean);
                } else {
                    dbNodes.push({ type: 'input', el: inp, orig: origVal, clean });
                    if (!textsToFetch.includes(clean)) textsToFetch.push(clean);
                }
            });

            if (!textsToFetch.length) return;

            fetch('/modules/hazard/api/translate.php', {
                method: 'POST',
                headers: { 'Content-Type': 'application/json' },
                body: JSON.stringify({ target: lang, texts: textsToFetch })
            })
            .then(r => r.json())
            .then(data => {
                if (!data || !data.translations) return;
                textsToFetch.forEach((srcText, idx) => {
                    const tr = data.translations[idx];
                    if (tr) {
                        dbCache[lang].set(srcText, tr);
                    }
                });
                isApplying = true;
                try {
                    dbNodes.forEach(item => {
                        const tr = dbCache[lang].get(item.clean);
                        if (!tr) return;
                        if (item.type === 'text') {
                            item.node.nodeValue = item.orig.replace(item.clean, tr);
                        } else if (item.type === 'input') {
                            item.el.value = tr;
                        }
                    });
                } finally {
                    isApplying = false;
                }
            })
            .catch(() => {});
        }, 120);
    }

    function updateSwitcherUI() {
        document.querySelectorAll('.lang-btn').forEach(btn => {
            btn.classList.toggle('active', btn.dataset.lang === currentLang);
        });
        document.documentElement.lang = currentLang === 'zh' ? 'zh-CN' : currentLang;
    }

    function setLanguage(lang) {
        if (!['id', 'en', 'zh'].includes(lang)) return;
        currentLang = lang;
        localStorage.setItem(STORAGE_KEY, lang);
        updateSwitcherUI();

        isApplying = true;
        try {
            translateNodeTree(document.body, currentLang);
        } finally {
            isApplying = false;
        }
        translateDynamicDatabaseContent(currentLang);
    }

    function startObserver() {
        if (observer) return;
        observer = new MutationObserver((mutations) => {
            if (isApplying) return;
            isApplying = true;
            try {
                for (const m of mutations) {
                    if (m.type === 'childList') {
                        m.addedNodes.forEach(n => {
                            if (n.nodeType === Node.ELEMENT_NODE) {
                                translateNodeTree(n, currentLang);
                            } else if (n.nodeType === Node.TEXT_NODE && n.parentElement) {
                                translateNodeTree(n.parentElement, currentLang);
                            }
                        });
                    }
                }
            } finally {
                isApplying = false;
            }
            translateDynamicDatabaseContent(currentLang);
        });
        observer.observe(document.body, { childList: true, subtree: true });
    }

    function init() {
        updateSwitcherUI();
        setLanguage(currentLang);
        startObserver();
    }

    function getLanguage() {
        return currentLang;
    }

    if (document.readyState === 'loading') {
        document.addEventListener('DOMContentLoaded', init);
    } else {
        init();
    }

    return { setLanguage, getLanguage, translateString, translateDynamicDatabaseContent };
})();
window.I18nTranslator = I18nTranslator;
