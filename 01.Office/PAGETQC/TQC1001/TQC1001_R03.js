/// <reference path="../../Script/reference.js" />

/* 페이지 로드 시 수행 */
// 출하검사 기준관리 (2026-12-17 신정수, TQC1001_R02 에서 복사)
//   품질팀용. 출고검사(OUTTEST)만 관리 (자주검사는 TQC1001_R02, 생산팀). 조회조건 검사구분 콤보를 출고검사로 고정·수정 불가
//   R02 와 다른 점: 검사항목을 검사항목관리(TQC1001_R01)에서 미리 등록하지 않고 [행추가] 로 이 화면에서 바로 입력
//     - 검사항목 칸은 등록된 출고검사 항목 목록에서 고르거나 새 이름을 직접 친다 (새 줄만 이름 입력 가능)
//     - 같은 항목 판단 : 출고검사 안에서 이름의 공백을 모두 빼고, 영문 대소문자·전각/반각 구분 없이 같으면 같은 항목
//     - 목록에 없는 이름은 STDCD 빈값으로 두고, 저장할 때 프로시저가 MSTSTD 에 자동 등록해 STDCD 를 붙인다
//     - 세부항목·세부공정·특성 열은 자주검사 전용이라 숨김 (2026-12-17 사용자 지시, 구분 열도 뺌)
var STDTP_FIX = 'OUTTEST';
var STDTP_FIX_NM = '출고검사';
function _fixStdTp() {
    ItsCombo.SetValue('cmb_STDTP', STDTP_FIX);
    ItsCombo.Disable('cmb_STDTP');
}

ItsPage.Load = function () {
    // 품목 리스트 그리드
    ItsGrid.Create('grid2', { isCheckBoxGrid: false }, [
        column.create("등록여부", "EXISTSYN", { width: 70, columnType: enumColumnTypes.check }),
        column.create('품목유형', 'ITEMCG', { width: 80, columnType: enumColumnTypes.combo, gpcd: 'DM100', align: 'center' }),
        column.create('품목ID', 'ITEMID', { hidden: true, width: 150, align: 'center' }),
        column.create('품목코드', 'ITEMCD', { width: 150 }),
        column.create('품명', 'ITEMNM', { width: 300 }),

        column.split()
    ]);

    // 리비전 리스트 그리드
    ItsGrid.Create('grid3', { isCheckBoxGrid: false }, [
        column.create('REVCD', 'REVCD', { width: 100, hidden: true }),
        column.create("사용중", "USEYN", { width: 50, columnType: enumColumnTypes.check }),
        column.create("리비전", "REVNUM", { width: 50, columnType: enumColumnTypes.number, decimalPrecision: 0 }),
        column.create("개정일", "REGDATE", { width: 95, align: 'center', columnType: enumColumnTypes.date, readOnly: false }),   // 갱신 시 오늘 날짜, 수정 가능
        column.create("작성자", "REVEMPNM", { width: 80, align: 'center', columnType: enumColumnTypes.combo, gpcd: 'EMPCD', readOnly: false }),                                      // 갱신 시 로그인 사용자, 수정 가능
        column.create("개정사유", "REVREASON", { width: 250, readOnly: false }),                                                   // 선택 입력
        column.create('도면', 'POP_DRAW', { width: 60, columnType: enumColumnTypes.button, iconCls: 'fa-image' }),   // 2026-12-03 도면 이미지 팝업 (리비전당 1장)
        column.create('도면파일', 'DRAWFILENAME', { width: 150 }),
        column.split()
    ]);

    // 검사항목 리스트 그리드
    ItsGrid.Create('grid4', { isCheckBoxGrid: true }, [
        column.create('REVCD', 'REVCD', { width: 100, hidden: true }),
        column.create("검사항목코드", "STDCD", { width: 100, hidden: true }),
        column.create('NEWYN', 'NEWYN', { width: 50, hidden: true }),   // Y = 행추가한 줄 (검사항목 이름 입력 가능)
        column.create('XLSERR', 'XLSERR', { width: 50, hidden: true }), // 엑셀 올리기에서 문제가 있던 칸 (',필드,필드,') → 빨간 배경
        column.create('XLSMSG', 'XLSMSG', { width: 50, hidden: true }), // 그 칸의 이유 (JSON {필드: 이유}) → 마우스를 올리면 툴팁
        column.create("검사항목", "STDNM", { width: 140, readOnly: false }),   // 새 줄만 입력 (beginningEdit 에서 막음). 목록(dataMap)은 _loadStdMaster
        // 세부항목·세부공정·특성은 자주검사 전용이라 숨김 (MSTRPTREV_DETAIL 키에 세부항목·세부공정이 있어 값은 그대로 저장·삭제에 씀, 새 줄은 빈값)
        column.create("세부항목", "STDPART", { width: 100, hidden: true }),
        column.create("세부공정", "PRCDETAIL", { width: 100, columnType: enumColumnTypes.combo, gpcd: 'PRCDETAIL', align: 'center', hidden: true }),
        column.create("특성", "FEATURE", { width: 100, align: 'center', hidden: true }),
        column.create("검사방법", "STDCHKTP", { width: 100, columnType: enumColumnTypes.combo, gpcd: 'STDCHKTP', readOnly: false, align: 'center'}),
        column.create("측정기기", "STDMACHINE", { width: 100, columnType: enumColumnTypes.combo, gpcd: 'STDMACHINE', readOnly: false, align: 'center'}),
        column.create("측정부위", "STDPOINT", { width: 100, columnType: enumColumnTypes.combo, gpcd: 'STDPOINT', readOnly: false, align: 'center' }),
        column.create("검사주기", "STDCYCLE", { width: 100, columnType: enumColumnTypes.combo, gpcd: 'STDCYCLE', readOnly: false, align: 'center' }),
        // L/R 유무는 자주검사 전용이라 이 화면에는 없음 (저장은 N)
        // 2026-12-01 판정기준 글자 입력: 측정 항목은 판정기준(STDJUDGE) 글자를 해석(JUDGE_PARSE)해 기준값·범위·오차(숨김)에 넣고 판정범위를 보여준다
        //   기준값·범위·오차는 지금처럼 저장 (자주검사·출하검사·SPC 등 다른 화면은 이 값으로 판정·표시)
        column.band('판정기준', {}, [
            column.create('판정기준', 'STDJUDGE', { width: 220, readOnly: false, multiLine: true }),
            column.create("단위", "STDUNIT", { width: 60, columnType: enumColumnTypes.combo, gpcd: 'STDUNIT', align: 'center', readOnly: false }),   // 새 항목은 직접 고를 수 있게 (판정기준 글자에 단위가 있으면 그 단위)
            column.create('판정범위', 'JUDGERANGE', { width: 140, align: 'center' }),   // 해석 결과 표시, 저장 안 함
            column.create('기준값', 'STDVAL', { width: 60, columnType: enumColumnTypes.number, decimalPrecision: 3, hidden: true }),
            column.create('범위', 'STDRANGE', { width: 60, columnType: enumColumnTypes.combo, gpcd: 'STDRANGE', align: 'center', hidden: true }),
            column.create('오차(-)', 'STDMINUS', { width: 60, columnType: enumColumnTypes.number, decimalPrecision: 3, hidden: true }),
            column.create('오차(+)', 'STDPLUS', { width: 60, columnType: enumColumnTypes.number, decimalPrecision: 3, hidden: true }),
        ]),

        column.create('시료수', 'SAMPLESIZE', { width: 60, columnType: enumColumnTypes.number, decimalPrecision: 2, readOnly: false }),        
        column.create('정렬순서', 'SORTNO', { width: 70, readOnly: false, columnType: enumColumnTypes.number, decimalPrecision: 0 }),
        column.create('비고', 'REMARK', { width: 100, readOnly: false }),
        // 2026-12-03 검사항목별 이미지(이미지·장수 열) 뺌 → 리비전 도면으로 (grid3 도면 열)
        column.split()
    ]);

    // 검사항목 이름은 행추가한 줄만 입력 (저장된 줄은 이름을 바꾸면 다른 항목이 되므로 막음)
    ItsGrid.Get('grid4').beginningEdit.addHandler(function (s, e) {
        var col = s.columns[e.col];
        if (col && col.binding == 'STDNM' && e.panel == s.cells) {
            if (ItsGrid.GetValue('grid4', e.row, 'NEWYN') != 'Y') e.cancel = true;
        }
    });

    // 엑셀 올리기에서 문제가 있던 칸은 빨간 배경 (줄의 XLSERR = ',필드,필드,'), 마우스를 올리면 이유(XLSMSG) 툴팁. 그 칸을 고치면 onChanged 에서 지움
    $('<style>.wj-flexgrid .wj-cell.tqc-xls-err:not(.wj-state-selected):not(.wj-state-multi-selected){background:#ffd6d6 !important;}</style>').appendTo('head');
    ItsGrid.Get('grid4').formatItem.addHandler(function (s, e) {
        if (e.panel != s.cells) return;
        var item = s.rows[e.row] ? s.rows[e.row].dataItem : null;
        var col = s.columns[e.col];
        var err = item && col && item.XLSERR ? String(item.XLSERR) : '';
        var on = err != '' && err.indexOf(',' + col.binding + ',') > -1;
        wijmo.toggleClass(e.cell, 'tqc-xls-err', on);
        if (on) e.cell.setAttribute('title', _xlsMsgGet(item)[col.binding] || '');
        else if (e.cell.classList) e.cell.removeAttribute('title');   // 칸은 다시 쓰이므로 지난 툴팁을 지움
    });

    ///*********************************************************************************************************************************************************************************/
    // 복사 팝업 그리드
    ItsGrid.Create('grid2_COPY', { isCheckBoxGrid: false }, [
        column.create('품목유형', 'ITEMCG', { width: 80, columnType: enumColumnTypes.combo, gpcd: 'DM100', align: 'center' }),
        column.create('품목ID', 'ITEMID', { width: 150, hidden: true }),
        column.create('품목코드', 'ITEMCD', { width: 150 }),
        column.create('품명', 'ITEMNM', { width: 300 }),
        column.split()
    ]);

    ItsGrid.Create('grid3_COPY', { isCheckBoxGrid: false }, [
        column.create('REVCD', 'REVCD', { width: 100, hidden: true }),
        column.create("사용중", "USEYN", { width: 70, columnType: enumColumnTypes.check }),
        column.create("리비전", "REVNUM", { width: 60, columnType: enumColumnTypes.number, decimalPrecision: 0 }),
        column.split()
    ]);

    ItsGrid.Create('grid4_COPY', { isCheckBoxGrid: true }, [
        column.create('REVCD', 'REVCD', { width: 100, hidden: true }),
        column.create("검사항목코드", "STDCD", { width: 100, hidden: true }),
        column.create("검사항목", "STDNM", { width: 100 }),
        column.create("세부항목", "STDPART", { width: 100, align: 'center' }),
        column.create("검사방법", "STDCHKTP", { width: 100, columnType: enumColumnTypes.combo, gpcd: 'STDCHKTP', align: 'center' }),
        column.create("측정기기", "STDMACHINE", { width: 100, columnType: enumColumnTypes.combo, gpcd: 'STDMACHINE', align: 'center'}),
        column.create("측정부위", "STDPOINT", { width: 100, columnType: enumColumnTypes.combo, gpcd: 'STDPOINT', align: 'center' }),
        column.create("검사주기", "STDCYCLE", { width: 100, columnType: enumColumnTypes.combo, gpcd: 'STDCYCLE', align: 'center' }),
        column.band('판정기준', {}, [
            column.create('기준값', 'STDVAL', { width: 60, columnType: enumColumnTypes.number, decimalPrecision: 2}),
            column.create("단위", "STDUNIT", { width: 60, columnType: enumColumnTypes.combo, gpcd: 'STDUNIT', align: 'center' }),
            column.create('범위', 'STDRANGE', { width: 60, columnType: enumColumnTypes.combo, gpcd: 'STDRANGE', align: 'center' }),
            column.create('오차(-)', 'STDMINUS', { width: 60, columnType: enumColumnTypes.number, decimalPrecision: 2}),
            column.create('오차(+)', 'STDPLUS', { width: 60, columnType: enumColumnTypes.number, decimalPrecision: 2 }),
            column.create('판정기준', 'STDJUDGE', { width: 150,  multiLine: true }),
        ]),

        column.create('시료수', 'SAMPLESIZE', { width: 60, columnType: enumColumnTypes.number, decimalPrecision: 2 }),
        column.create('정렬순서', 'SORTNO', { width: 70, columnType: enumColumnTypes.number, decimalPrecision: 0 }),
        column.create('비고', 'REMARK', { width: 100 }),
        column.split()
    ]);

    // 2026-12-17 검사방법·측정기기·측정부위·검사주기·단위 목록 칸 맨 아래 "목록 관리…" → 이 화면에서 목록 추가·수정·삭제 (TQC1001_CODE.js)
    CODE_MNG_INIT('grid4', ['grid4_COPY']);

    ItsCombo.SetValue('cmb_FACTORYCD', '07');   // 공장 기본값 (onChanged 로 품목 find 법인·공장도 들어감)
    _fixStdTp();
};

/* 공장이 정해지면 품목 find 에 법인(REF01)·공장(REF03) 넣기. 법인코드는 공장 콤보 목록 줄의 REF01(DC_COMBO FACTORYCD) */
ItsCombo.Event('cmb_FACTORYCD').onChanged = function (value) {
    var companycd = $('#cmb_FACTORYCD').siblings('ul').children('li').filter('[data-value="' + value + '"]').attr('data-ref01');
    if (companycd == undefined || companycd == 'undefined') companycd = '';
    ItsFind.SetRef01('sdiv1_find_ITEMID', companycd);
    ItsFind.SetRef03('sdiv1_find_ITEMID', value);
};
/*********************************************************************************************************************************************************************************/
/* 조회 - 품목조회 (grid2) */
//   조회하면 바로 출하검사 대상 품목 목록 (검사구분은 조회조건 cmb_STDTP = OUTTEST)
ItsButton.EventSearch = function () {
    _fixStdTp();   // 초기화 버튼 등으로 바뀌어도 출고검사로

    ItsGrid.Clear('grid2');
    ItsGrid.Clear('grid3');
    ItsGrid.Clear('grid4');
    // 품목 조회
    var maria = new ItsMaria('TQC1001_R03 ', 'LIST_MSTITEM');

    maria.AddPanel('sdiv1');   // STDTP 는 조회조건 콤보

    maria.CallProc();

    if (maria.isError) {
        maria.ShowErrMsg();
        return;
    }

    ItsGrid.SetStore('grid2', maria.store.YnToBool('EXISTSYN'));
    ItsGrid.Get('grid2').autoSizeColumns();
    ItsMsg.Toast(maria.store.Length() + '건이 조회되었습니다.');
};

// 품목 선택시 - 검사리비전 조회(grid3) (3d측정값 부분 더 필요함)
ItsGrid.Event('grid2').onSelect = function (rowIndex, field) {
    //ItsGrid.Clear('grid_detail');
    ItsGrid.Clear('grid3');
    ItsGrid.Clear('grid4');
    // 검사리비전 조회 
    var maria = new ItsMaria('TQC1001_R03', 'LIST_RPTREV');

    maria.AddParam('STDTP', STDTP_FIX);
    maria.AddParam('ITEMID', ItsGrid.GetValue('grid2', ItsGrid.GetCurrentIndex('grid2'), 'ITEMID'));

    maria.CallProc();

    if (maria.isError) {
        maria.ShowErrMsg();
        return;
    }

    ItsButton.Show('btn_COPY_POP');
    ItsButton.Show('btn_ADD_ROW');
    ItsButton.Show('btn_COPY_LIST');
    ItsButton.Show('btn_XLS_UPLOAD');
    ItsButton.Show('btn_SAVE_DETAIL');
    ItsButton.Show('btn_DEL_DETAIL');
   
    ItsGrid.SetStore('grid3', maria.store.YnToBool('USEYN'));
};

// 리비전 선택시 -  검사항목리스트 조회(grid4)
ItsGrid.Event('grid3').onSelect = function (rowIndex) {
    // 검사항목 리스트 조회 
    ItsGrid.Clear('grid4');

    var maria = new ItsMaria('TQC1001_R03 ', 'LIST_MSTRPTREV_DETAIL');
    maria.AddParam('REVCD', ItsGrid.GetValue('grid3', rowIndex, 'REVCD'));

    maria.CallProc();
    if (maria.isError) {
        maria.ShowErrMsg();
        return;
    }

    ItsGrid.SetStore('grid4', maria.store);
    _judgeRefreshAll();
    _loadStdMaster();   // 검사항목 이름 목록 (저장 뒤 새로 등록된 항목도 들어감)
};

/*********************************************************************************************************************************************************************************/
// 2026-12-01 판정기준 글자 입력 → 기준값·범위·오차 해석 (측정 항목 STDCHKTP 02 만, 관능은 설명 글자 그대로)
//
//   글자                                   범위(STDRANGE)   기준값 / 오차(-) / 오차(+)     판정범위
//   82 ±0.05  (82+-0.05)                   06 ~             82 / -0.05 / 0.05              81.95 ~ 82.05
//   82 +0.086/+0.051 (위·아래 공차, 부호)  06 ~             82 / 0.051 / 0.086             82.051 ~ 82.086
//   2 0/-0.1  (2 +0/-0.1, 한쪽 부호 생략)  06 ~             2 / -0.1 / 0                   1.9 ~ 2
//   81.9~82.1                              06 ~             81.9 / 0 / 0.2                 81.9 ~ 82.1
//   2.5 이하 / 2.5 최대 / ≤2.5 / MAX 2.5   01 최대          2.5                            2.5 이하
//   2.5 이내                               04 이내          2.5                            2.5 이하
//   30 이상 / ≥30                          03 이상          30                             30 이상
//   30 최소 / MIN 30                       02 최소          30                             30 이상
//   5 / =5                                 05 =             5                              5
//
//   하한·상한은 지금과 같은 규칙 (판정 화면 TQM1002 JUDGE_ROW 등과 같음)
//     01 최대 / 04 이내 : 상한 = 기준값,  02 최소 / 03 이상 : 하한 = 기준값,  05 = : 기준값,  06 ~ : 기준값 + 오차(-) ~ 기준값 + 오차(+)
//   글자에 단위(mm, ø, MPa, % …)가 있으면 단위 공통코드(STDUNIT) 이름과 맞춰 그 줄 단위로 씀. 없는 단위면 막음 (자동 생성 안 함)
var _judgeSetting = false;   // 해석 결과를 그리드에 넣는 중 (onChanged 건너뜀)

function _round8(v) { return Math.round(v * 100000000) / 100000000; }

// 소수 자릿수 ("0.25" → 2), 자릿수로 정리한 숫자 (0.5 - 0.1 = 0.39999… → 0.4)
function _decimals(numText) { var p = String(numText).split('.'); return p.length > 1 ? p[1].length : 0; }
function _fix(value, dec) { return parseFloat(Number(value).toFixed(dec)); }

// 단위 공통코드 목록 (그리드 단위 콤보와 같은 목록)
function _unitOptions() { return _xlsOptions('STDUNIT'); }

// 2026-12-01 단위 비교용 글자: 지름 기호(Ø ⌀ Φ φ ∅ ø)는 모두 같은 것으로, 대소문자 구분 없음
function _unitKey(u) { return String(u).replace(/[Ø⌀Φφ∅ø]/g, 'ø').toUpperCase(); }

// 글자 → { STDRANGE, STDVAL, STDMINUS, STDPLUS, STDUNIT('' = 글자에 단위 없음), ERROR(안내문), SHORT(판정범위 칸에 보일 짧은 원인) }
function JUDGE_PARSE(text) {
    var r = { STDRANGE: '', STDVAL: 0, STDMINUS: 0, STDPLUS: 0, STDUNIT: '', ERROR: '', SHORT: '' };
    var s = $.trim(text || '');
    if (s == '') {
        r.ERROR = '판정기준을 입력하세요.';
        r.SHORT = '판정기준 없음';
        return r;
    }

    // 공백·천단위 쉼표 제거, 비슷한 기호 통일 (지름 기호도 하나로)
    var t = s.replace(/\s+/g, '').replace(/,/g, '')
        .replace(/[＋]/g, '+').replace(/[－−–—]/g, '-').replace(/[～〜]/g, '~').replace(/[＝]/g, '=')
        .replace(/\+\/-|\+-|-\+/g, '±').replace(/<=/g, '≤').replace(/>=/g, '≥')
        .replace(/[Ø⌀Φφ∅]/g, 'ø');
    var T = _unitKey(t);

    if (!/\d/.test(T)) {
        r.ERROR = '측정 항목은 숫자 기준을 입력하세요.\n예) 82 ±0.05 / 82 +0.086/+0.051 / 81.9~82.1 / 2.5 이하 / 30 이상 / 5';
        r.SHORT = '숫자 없음';
        return r;
    }

    // 단위 글자 (숫자·기호·판정 낱말을 뺀 나머지)
    var rest = T.replace(/MAX|MIN/g, ' ').replace(/이하|이상|이내|최대|최소/g, ' ')
        .replace(/[0-9.±+\-\/~=≤≥<>↑↓()\[\]]/g, ' ');
    var units = rest.split(/\s+/).filter(function (u) { return u != ''; })
        .filter(function (u, i, a) { return a.indexOf(u) == i; });
    if (units.length > 1) {
        r.ERROR = '단위가 여러 개 적혀 있습니다. (' + units.join(', ') + ')';
        r.SHORT = '단위 여러 개 (' + units.join(', ') + ')';
        return r;
    }
    if (units.length == 1) {
        var hit = null;
        _unitOptions().forEach(function (o) {
            if (_unitKey(o.name) == units[0] || _unitKey(o.code) == units[0]) hit = o;
        });
        if (hit == null) {
            r.ERROR = "단위 '" + units[0] + "' 이(가) 단위 공통코드(STDUNIT)에 없습니다.\n공통코드에 먼저 등록하거나 단위를 빼고 적으세요.";
            r.SHORT = "단위 '" + units[0] + "' 없음";
            return r;
        }
        r.STDUNIT = hit.code;
    }

    var N = '(-?\\d+(?:\\.\\d+)?)';   // 숫자 (부호 있을 수 있음)
    var S = '([+\\-]\\d+(?:\\.\\d+)?)';   // 부호 있는 공차
    var m, dec;

    // 기준 ± 공차
    m = T.match(new RegExp(N + '[^\\d±]*±' + N));
    if (m) {
        dec = Math.max(_decimals(m[1]), _decimals(m[2]));
        r.STDRANGE = '06'; r.STDVAL = _fix(m[1], dec);
        r.STDPLUS = _fix(Math.abs(parseFloat(m[2])), dec); r.STDMINUS = _fix(-r.STDPLUS, dec);
        return r;
    }

    // 기준 +위공차/-아래공차 (부호 필수, 순서 상관없음)
    m = T.match(new RegExp('^[^\\d\\-]*' + N + '[^\\d+\\-]*' + S + '/' + S));
    if (m) {
        dec = Math.max(_decimals(m[1]), _decimals(m[2]), _decimals(m[3]));
        var a = parseFloat(m[2]), b = parseFloat(m[3]);
        r.STDRANGE = '06'; r.STDVAL = _fix(m[1], dec);
        r.STDMINUS = _fix(Math.min(a, b), dec); r.STDPLUS = _fix(Math.max(a, b), dec);
        return r;
    }

    // 2026-12-07 기준 위공차/아래공차 에서 한쪽 부호 생략 (예: 2 0/-0.1 → 2 +0/-0.1, 공백으로 기준값과 구분)
    //   부호 있는 쪽의 반대 부호로 보고, 둘 다 부호가 없으면 해석 안 함
    var ts = s.replace(/,/g, '').replace(/[＋]/g, '+').replace(/[－−–—]/g, '-').replace(/[Ø⌀Φφ∅]/g, 'ø');
    m = ts.match(new RegExp('^[^\\d\\-]*' + N + '\\s+([+\\-]?\\d+(?:\\.\\d+)?)\\s*/\\s*([+\\-]?\\d+(?:\\.\\d+)?)'));
    if (m) {
        var sg1 = /^[+\-]/.test(m[2]), sg2 = /^[+\-]/.test(m[3]);
        if (sg1 != sg2) {
            var t1 = parseFloat(m[2]), t2 = parseFloat(m[3]);
            if (!sg1) t1 = (t2 < 0 ? 1 : -1) * Math.abs(t1);   // 부호 없는 쪽
            else t2 = (t1 < 0 ? 1 : -1) * Math.abs(t2);
            dec = Math.max(_decimals(m[1]), _decimals(m[2].replace(/^[+\-]/, '')), _decimals(m[3].replace(/^[+\-]/, '')));
            r.STDRANGE = '06'; r.STDVAL = _fix(m[1], dec);
            r.STDMINUS = _fix(Math.min(t1, t2), dec); r.STDPLUS = _fix(Math.max(t1, t2), dec);
            return r;
        }
    }

    // 하한 ~ 상한
    m = T.match(new RegExp(N + '[^\\d~]*~[^\\d\\-]*' + N));
    if (m) {
        var lo = Math.min(parseFloat(m[1]), parseFloat(m[2])), hi = Math.max(parseFloat(m[1]), parseFloat(m[2]));
        dec = Math.max(_decimals(m[1]), _decimals(m[2]));
        r.STDRANGE = '06'; r.STDVAL = _fix(lo, dec); r.STDMINUS = 0; r.STDPLUS = _fix(hi - lo, dec);
        return r;
    }

    // 상한·하한 낱말 (이내 → 04, 최대·이하 → 01, 최소 → 02, 이상 → 03)
    var nums = T.match(/-?\d+(?:\.\d+)?/g) || [];
    if (nums.length == 1) {
        var v = _fix(nums[0], _decimals(nums[0]));
        if (/이내/.test(T)) { r.STDRANGE = '04'; r.STDVAL = v; return r; }
        if (/최대|이하|MAX|↓|≤|</.test(T)) { r.STDRANGE = '01'; r.STDVAL = v; return r; }
        if (/최소|MIN/.test(T)) { r.STDRANGE = '02'; r.STDVAL = v; return r; }
        if (/이상|↑|≥|>/.test(T)) { r.STDRANGE = '03'; r.STDVAL = v; return r; }
        r.STDRANGE = '05'; r.STDVAL = v;   // 숫자 하나 (=5, 5)
        return r;
    }

    r.ERROR = '판정기준을 해석하지 못했습니다. 아래 형식으로 입력하세요.\n'
        + '82 ±0.05 / 82 +0.086/+0.051 / 81.9~82.1 / 2.5 이하 / 30 이상 / 5';
    r.SHORT = nums.length > 1 ? '숫자 ' + nums.length + '개, 형식 확인' : '형식 확인';
    return r;
}

// 저장된 값 → 판정기준 글자 (판정기준 글자가 빈 기존 측정 줄을 보여줄 때)
function JUDGE_TEXT(range, val, minus, plus) {
    var v = Number(val) || 0, mi = Number(minus) || 0, pl = Number(plus) || 0;
    var sg = function (x) { return (x >= 0 ? '+' : '') + _round8(x); };
    switch (range) {
        case '01': return _round8(v) + ' 최대';
        case '02': return _round8(v) + ' 최소';
        case '03': return _round8(v) + ' 이상';
        case '04': return _round8(v) + ' 이내';
        case '05': return String(_round8(v));
        case '06':
            if (mi == 0 && pl == 0) return String(_round8(v));
            if (_round8(mi) == _round8(-pl)) return _round8(v) + ' ±' + _round8(pl);
            if (mi == 0) return _round8(v) + '~' + _round8(v + pl);   // 하한 ~ 상한 으로 저장된 줄
            return _round8(v) + ' ' + sg(pl) + '/' + sg(mi);
    }
    return '';
}

// 판정범위 표시 글자 (하한·상한 규칙은 위 설명과 같음)
function JUDGE_RANGE_TEXT(range, val, minus, plus) {
    var v = Number(val) || 0, mi = Number(minus) || 0, pl = Number(plus) || 0;
    if (range === '01' || range === '04') return _round8(v) + ' 이하';
    if (range === '02' || range === '03') return _round8(v) + ' 이상';
    if (range === '05') return String(_round8(v));
    if (range === '06') return _round8(v + mi) + ' ~ ' + _round8(v + pl);
    return '';
}

// 2026-12-16 자주검사(PRCTEST)는 해석 못 하는 판정기준도 저장 (범위 빈값·기준값·오차 0 = 자동판정 안 함, 현장·태블릿에서 작업자가 판정 칸을 눌러 합격/불합격)
//   다른 검사구분(출하검사 등)은 지금처럼 저장을 막음. 판정기준 글자가 비어 있으면 자주검사도 막음
var JUDGERANGE_NOPARSE = '⚠ 해석 불가 (직접 판정)';
function _isPrcTest() {
    return STDTP_FIX == 'PRCTEST';
}
function _allowNoParse(judgeText) {
    return _isPrcTest() && $.trim(judgeText || '') != '';
}

// 한 줄 판정기준 글자를 해석해 숨김 칸(기준값·범위·오차·단위)에 넣고 판정범위 표시 (측정 항목만)
//   해석이 안 되면 판정범위에 '확인 필요' 만 표시 (저장할 때 막음)
//   2026-12-16 자주검사는 해석이 안 되면 범위 빈값·기준값·오차 0 으로 두고 '해석 불가 (직접 판정)' 표시 (저장됨)
function _judgeApply(rowIndex) {
    if (rowIndex == undefined || rowIndex < 0 || rowIndex >= ItsGrid.Length('grid4')) return;

    _judgeSetting = true;
    if (ItsGrid.GetValue('grid4', rowIndex, 'STDCHKTP') === '02') {
        var r = JUDGE_PARSE(ItsGrid.GetValue('grid4', rowIndex, 'STDJUDGE'));
        if (r.ERROR != '' && _allowNoParse(ItsGrid.GetValue('grid4', rowIndex, 'STDJUDGE'))) {
            ItsGrid.SetValue('grid4', rowIndex, 'STDRANGE', '');
            ItsGrid.SetValue('grid4', rowIndex, 'STDVAL', 0);
            ItsGrid.SetValue('grid4', rowIndex, 'STDMINUS', 0);
            ItsGrid.SetValue('grid4', rowIndex, 'STDPLUS', 0);
            ItsGrid.SetValue('grid4', rowIndex, 'JUDGERANGE', JUDGERANGE_NOPARSE);
        } else if (r.ERROR == '') {
            ItsGrid.SetValue('grid4', rowIndex, 'STDRANGE', r.STDRANGE);
            ItsGrid.SetValue('grid4', rowIndex, 'STDVAL', r.STDVAL);
            ItsGrid.SetValue('grid4', rowIndex, 'STDMINUS', r.STDMINUS);
            ItsGrid.SetValue('grid4', rowIndex, 'STDPLUS', r.STDPLUS);
            if (r.STDUNIT != '') ItsGrid.SetValue('grid4', rowIndex, 'STDUNIT', r.STDUNIT);
            ItsGrid.SetValue('grid4', rowIndex, 'JUDGERANGE', JUDGE_RANGE_TEXT(r.STDRANGE, r.STDVAL, r.STDMINUS, r.STDPLUS));
        } else {
            ItsGrid.SetValue('grid4', rowIndex, 'JUDGERANGE', '확인: ' + r.SHORT);   // 2026-12-01 짧은 원인 표시
        }
    } else {
        // 관능 등: 기준값·오차는 0 (지금과 같음), 판정기준은 설명 글자
        ItsGrid.SetValue('grid4', rowIndex, 'STDVAL', 0);
        ItsGrid.SetValue('grid4', rowIndex, 'STDMINUS', 0);
        ItsGrid.SetValue('grid4', rowIndex, 'STDPLUS', 0);
        ItsGrid.SetValue('grid4', rowIndex, 'JUDGERANGE', '');
    }
    _judgeSetting = false;
}

// 조회·추가 직후: 판정기준 글자가 빈 측정 줄은 저장된 값으로 글자를 만들어 보여주고, 판정범위 표시 (행 체크는 하지 않음)
function _judgeRefreshAll() {
    _judgeSetting = true;
    for (var i = 0; i < ItsGrid.Length('grid4'); i++) {
        var range = ItsGrid.GetValue('grid4', i, 'STDRANGE');
        var val = ItsGrid.GetValue('grid4', i, 'STDVAL'), mi = ItsGrid.GetValue('grid4', i, 'STDMINUS'), pl = ItsGrid.GetValue('grid4', i, 'STDPLUS');

        if (ItsGrid.GetValue('grid4', i, 'STDCHKTP') !== '02') {
            ItsGrid.SetValue('grid4', i, 'JUDGERANGE', '');
            continue;
        }
        if ($.trim(ItsGrid.GetValue('grid4', i, 'STDJUDGE') || '') == '') {
            ItsGrid.SetValue('grid4', i, 'STDJUDGE', JUDGE_TEXT(range, val, mi, pl));
        }
        var r = JUDGE_PARSE(ItsGrid.GetValue('grid4', i, 'STDJUDGE'));
        if (r.ERROR != '' && range == '' && _allowNoParse(ItsGrid.GetValue('grid4', i, 'STDJUDGE'))) {
            ItsGrid.SetValue('grid4', i, 'JUDGERANGE', JUDGERANGE_NOPARSE);   // 2026-12-16 자주검사 해석 불가 기준 (직접 판정)
            continue;
        }
        ItsGrid.SetValue('grid4', i, 'JUDGERANGE', r.ERROR == ''
            ? JUDGE_RANGE_TEXT(r.STDRANGE, r.STDVAL, r.STDMINUS, r.STDPLUS)
            : (range != '' ? JUDGE_RANGE_TEXT(range, val, mi, pl) + ' (확인: ' + r.SHORT + ')' : '확인: ' + r.SHORT));   // 2026-12-01 짧은 원인 표시
    }
    _judgeSetting = false;
}

/*********************************************************************************************************************************************************************************/
// 리비전 갱신 버튼
ItsButton.Event('btn_RENEW_REV').onClick = function () {
    ItsMsg.Confirm("갱신하시겠습니까?", function () {
        var maria2 = new ItsMaria('TQC1001_R03', 'RENEW_REV');

        maria2.AddParam('STDTP', STDTP_FIX);
        maria2.AddParam('ITEMID', ItsGrid.GetValue('grid2', ItsGrid.GetCurrentIndex('grid2'), 'ITEMID'));
        maria2.AddParam('OLDREVCD', ItsGrid.GetValue('grid3', ItsGrid.GetCurrentIndex('grid3'), 'REVCD'));
        maria2.CallProc();

        if (maria2.isError) {
            maria2.ShowErrMsg();
            return;
        }


        ItsGrid.Setkey('grid3', 'REVCD', maria2.store.data[0]['REVCD']);

        // 리비전 리스트 조회
        ItsGrid.Event('grid2').onSelect(ItsGrid.GetCurrentIndex('grid2'));   // (R02 의 grid_MSTITEM 은 없는 그리드라 grid2 로)
    });
};

// 리비전 저장 버튼 (선택한 리비전의 개정일·작성자·개정사유)
ItsButton.Event('btn_SAVE_REV').onClick = function () {
    var rowIndex = ItsGrid.GetCurrentIndex('grid3');
    var revcd = ItsGrid.GetValue('grid3', rowIndex, 'REVCD');

    if (revcd == undefined || revcd == '') {
        ItsMsg.Alert('리비전을 선택하세요.');
        return;
    }

    ItsMsg.Confirm("리비전 정보를 저장하시겠습니까?", function () {
        var maria = new ItsMaria('TQC1001_R03', 'UPDATE_REV');

        maria.AddParam('REVCD', revcd);
        maria.AddParam('REGDATE', ItsGrid.GetValue('grid3', rowIndex, 'REGDATE'));
        maria.AddParam('REVEMPNM', ItsGrid.GetValue('grid3', rowIndex, 'REVEMPNM'));
        maria.AddParam('REVREASON', ItsGrid.GetValue('grid3', rowIndex, 'REVREASON'));
        maria.CallProc();

        if (maria.isError) {
            maria.ShowErrMsg();
            return;
        }

        ItsMsg.Toast('저장되었습니다.');

        // 리비전 리스트 재조회 후 저장한 리비전 선택
        ItsGrid.Event('grid2').onSelect(ItsGrid.GetCurrentIndex('grid2'));
        ItsGrid.Setkey('grid3', 'REVCD', revcd);
    });
};

// 리비전 삭제 버튼
ItsButton.Event('btn_DEL_REV').onClick = function () {

    // 리비전 삭제
    var maria = new ItsMaria('TQC1001_R03 ', 'DEL_REV');

    maria.AddParam('STDTP', STDTP_FIX);
    maria.AddParam('ITEMID', ItsGrid.GetValue('grid2', ItsGrid.GetCurrentIndex('grid2'), 'ITEMID'));
    maria.AddParam('REVCD', ItsGrid.GetValue('grid3', ItsGrid.GetCurrentIndex('grid3'), 'REVCD'));
    maria.CallProc();

    if (maria.isError) {
        maria.ShowErrMsg();
        return;
    }

    // 리비전 리스트 조회
    ItsGrid.Event('grid2').onSelect(ItsGrid.GetCurrentIndex('grid2'));
}


///*********************************************************************************************************************************************************************************/
// 검사항목 직접 입력 (R02 의 추가(팝업) 대신)
//   등록된 출고검사 항목(MSTSTD) 목록 : 검사항목 칸 목록(dataMap)·이름 비교·엑셀 올리기에서 같이 씀
var _stdMaster = { list: [], byName: {}, byKey: {} };   // byName = 앞뒤 공백만 뺀 이름, byKey = _stdKey 이름

// 같은 항목 비교용 이름 : 공백 모두 제거, 전각 → 반각, 영문 대문자 ("내 경" = "내경", "ＯＤ" = "od")
function _stdKey(name) {
    return String(name || '')
        .replace(/[！-～]/g, function (c) { return String.fromCharCode(c.charCodeAt(0) - 0xFEE0); })
        .replace(/[\s　]+/g, '')
        .toUpperCase();
}

function _loadStdMaster() {
    var maria = new ItsMaria('TQC1001_R03', 'LIST_STD');
    maria.AddParam('STDTP', STDTP_FIX);
    maria.CallProc();
    if (maria.isError) {
        maria.ShowErrMsg();
        return false;
    }

    _stdMaster = { list: maria.store.data, byName: {}, byKey: {} };
    var names = [];
    for (var i = 0; i < maria.store.Length(); i++) {
        var d = maria.store.data[i];
        var nm = $.trim(d.STDNM || '');
        if (nm == '') continue;
        if (!_stdMaster.byName[nm]) { _stdMaster.byName[nm] = d; names.push({ STDNM: nm }); }
        var key = _stdKey(nm);
        if (!_stdMaster.byKey[key]) _stdMaster.byKey[key] = d;   // 같은 이름이 여럿이면 STDCD 가 가장 작은 것 (프로시저 정렬)
    }

    // 검사항목 칸 : 목록에서 고르거나 목록에 없는 이름을 직접 입력 (isEditable)
    var map = new wijmo.grid.DataMap(names, 'STDNM', 'STDNM');
    map.isEditable = true;
    ItsGrid.Get('grid4').columns[ItsGrid.$colIndex('grid4', 'STDNM')].dataMap = map;
    return true;
}

// 등록된 항목으로 연결 : STDCD 를 붙이고, 비어 있는 칸만 마스터 값으로 채움
function _stdLink(rowIndex, m) {
    _judgeSetting = true;
    ItsGrid.SetValue('grid4', rowIndex, 'STDCD', m.STDCD);
    ['STDCHKTP', 'STDMACHINE', 'STDPOINT', 'STDCYCLE', 'STDUNIT', 'STDJUDGE'].forEach(function (f) {
        var v = ItsGrid.GetValue('grid4', rowIndex, f);
        if ((v === undefined || v === null || $.trim(String(v)) === '') && m[f] != undefined && m[f] !== '') {
            ItsGrid.SetValue('grid4', rowIndex, f, m[f]);
        }
    });
    _judgeSetting = false;
    _judgeApply(rowIndex);
}

// 새 줄의 검사항목 이름이 바뀌었을 때
//   - 등록된 이름과 똑같으면 그 항목으로 연결
//   - 공백·대소문자·전각만 다르면 확인창 : 예 = 등록된 이름으로 바꿔 연결, 아니오 = 이름을 비움 (같은 항목을 두 개 만들 수 없음)
//   - 없으면 새 항목 : STDCD 빈값 (저장할 때 자동 등록)
function _stdNameApply(rowIndex) {
    if (ItsGrid.GetValue('grid4', rowIndex, 'NEWYN') != 'Y') return;

    var nm = $.trim(ItsGrid.GetValue('grid4', rowIndex, 'STDNM') || '');
    if (nm == '') {
        ItsGrid.SetValue('grid4', rowIndex, 'STDCD', '');
        return;
    }

    var exact = _stdMaster.byName[nm];
    if (exact) { _stdLink(rowIndex, exact); return; }

    var same = _stdMaster.byKey[_stdKey(nm)];
    if (same) {
        ItsMsg.Confirm("'" + same.STDNM + "' 이(가) 이미 등록되어 있습니다.<br/>그 항목으로 쓰시겠습니까?<br/><br/>(아니오를 누르면 이름을 비웁니다. 같은 항목은 두 번 등록할 수 없습니다.)",
            function () {
                ItsGrid.SetValue('grid4', rowIndex, 'STDNM', same.STDNM);   // onChanged → 똑같은 이름이라 연결됨
                _stdNameApply(rowIndex);
            },
            function () {
                ItsGrid.SetValue('grid4', rowIndex, 'STDNM', '');
                _stdNameApply(rowIndex);
            });
        return;
    }

    ItsGrid.SetValue('grid4', rowIndex, 'STDCD', '');
}

// [행추가] : 맨 아래 빈 줄 (검사항목 이름을 치거나 목록에서 고름)
ItsButton.Event('btn_ADD_ROW').onClick = function () {
    if (ItsGrid.Length('grid3') < 1 || ItsGrid.GetCurrentIndex('grid3') < 0) {
        ItsMsg.Alert('리비전을 선택하세요.');
        return;
    }

    var indx = ItsGrid.Length('grid4');
    var sortNo = indx > 0 ? (Number(ItsGrid.GetValue('grid4', indx - 1, 'SORTNO')) || 0) + 1 : 1;

    ItsGrid.AddRow('grid4', indx, {
        isRowCheck: true, NEWYN: 'Y', REVCD: '', STDCD: '', STDNM: '',
        STDPART: '', PRCDETAIL: '', FEATURE: '', STDCHKTP: '', STDMACHINE: '', STDPOINT: '', STDCYCLE: '',
        STDJUDGE: '', STDUNIT: '', JUDGERANGE: '', STDVAL: 0, STDRANGE: '', STDMINUS: 0, STDPLUS: 0,
        SAMPLESIZE: 1, SORTNO: sortNo, REMARK: ''
    });
    _judgeRefreshAll();
    ItsGrid.SelectRow('grid4', indx);
}

// "저장" 버튼
ItsButton.Event('btn_SAVE_DETAIL').onClick = function () {

    // 새 줄(행추가) 확인 : 검사항목 이름·검사방법 필수
    for (var n = 0; n < ItsGrid.Length('grid4'); n++) {
        if (!ItsGrid.IsChecked('grid4', n) || ItsGrid.GetValue('grid4', n, 'NEWYN') != 'Y') continue;
        if ($.trim(ItsGrid.GetValue('grid4', n, 'STDNM') || '') == '') {
            ItsGrid.SelectRow('grid4', n);
            ItsMsg.Alert((n + 1) + '행 검사항목을 입력하세요.');
            return;
        }
        if ($.trim(ItsGrid.GetValue('grid4', n, 'STDCHKTP') || '') == '') {
            ItsGrid.SelectRow('grid4', n);
            ItsMsg.Alert((n + 1) + '행 검사방법을 선택하세요.\n - 검사항목 : ' + ItsGrid.GetValue('grid4', n, 'STDNM'));
            return;
        }
    }

    // 2026-11-27 검사항목 + 세부항목 + 세부공정 중복 검사: 중복된 줄을 모두 모아 행 번호와 값을 같이 보여줌
    //   (이 화면은 세부항목·세부공정을 숨겨 새 줄은 빈값이라 사실상 검사항목 중복 검사)
    //   신규 줄(STDCD 없음)은 비교용 이름(_stdKey)으로 같은 항목인지 봄
    var comboRows = {};   // 조합 → 행 번호(0부터) 목록
    var comboOrder = [];
    var prcdetailMap = ItsGrid.Get('grid4').columns[ItsGrid.$colIndex('grid4', 'PRCDETAIL')].dataMap;

    for (var i = 0; i < ItsGrid.Length('grid4'); i++) {
        var stdcd = (ItsGrid.GetValue('grid4', i, 'STDCD') || '').trim();
        var stdpart = (ItsGrid.GetValue('grid4', i, 'STDPART') || '').trim();
        var prcdetail = (ItsGrid.GetValue('grid4', i, 'PRCDETAIL') || '').trim();
        if (stdcd === '') {
            var key0 = _stdKey(ItsGrid.GetValue('grid4', i, 'STDNM'));
            var hit0 = _stdMaster.byKey[key0];
            stdcd = hit0 ? String(hit0.STDCD) : (key0 === '' ? '' : 'NEW:' + key0);
        }

        if (stdcd !== '') {

            var comboKey = stdcd + '|' +
                (stdpart === '' ? 'NULL' : stdpart) + '|' +
                (prcdetail === '' ? 'NULL' : prcdetail);

            if (!comboRows[comboKey]) {
                comboRows[comboKey] = [];
                comboOrder.push(comboKey);
            }
            comboRows[comboKey].push(i);
        }
    }

    var dupLines = [];
    var firstDupRow = -1;
    for (var k = 0; k < comboOrder.length; k++) {
        var rows = comboRows[comboOrder[k]];
        if (rows.length < 2) continue;

        var r = rows[0];
        if (firstDupRow < 0) firstDupRow = rows[1];
        // 세부항목·세부공정은 숨긴 칸이라 값이 있을 때만 같이 보여줌
        var dupPart = (ItsGrid.GetValue('grid4', r, 'STDPART') || '').trim();
        var dupPrc = (ItsGrid.GetValue('grid4', r, 'PRCDETAIL') || '').trim();
        var dupPrcNm = (dupPrc !== '' && prcdetailMap) ? (prcdetailMap.getDisplayValue(dupPrc) || dupPrc) : dupPrc;

        dupLines.push(' · ' + rows.map(function (n) { return (n + 1) + '행'; }).join(', ') + ' : '
            + (ItsGrid.GetValue('grid4', r, 'STDNM') || '')
            + (dupPart === '' ? '' : ' / ' + dupPart)
            + (dupPrc === '' ? '' : ' / ' + dupPrcNm));
    }

    if (dupLines.length > 0) {
        ItsGrid.SelectRow('grid4', firstDupRow);
        ItsMsg.Alert('같은 검사항목이 중복되었습니다.\n\n' + dupLines.join('\n'));
        return;
    }

    ItsMsg.Confirm("저장하시겠습니까?", function () {
        // 디테일정보 저장(검사항목 리스트)
        var maria2 = new ItsMaria('TQC1001_R03', 'UPDATE_MSTRPTREV_DETAIL');

        maria2.AddParam('REVCD', ItsGrid.GetValue('grid3', ItsGrid.GetCurrentIndex('grid3'), 'REVCD'));
        maria2.AddParam('STDTP', STDTP_FIX);   // 신규 검사항목을 MSTSTD 에 등록할 검사구분

        for (var i = 0; i < ItsGrid.Length('grid4'); i++) {
            if (ItsGrid.IsChecked('grid4', i)) {

                var samplesize = ItsGrid.GetValue('grid4', i, 'SAMPLESIZE');

                if (samplesize == '') {
                    ItsMsg.Alert('시료수 값이 비어있습니다');
                    return;
                }
                // 출하검사 등록 측정치가 X1~X10 이라 시료수는 1~10 정수 (2026-11-26 사용자 지시)
                if (Number(samplesize) < 1 || Number(samplesize) > 10 || Number(samplesize) !== Math.floor(Number(samplesize))) {
                    ItsMsg.Alert('시료수는 1~10 사이의 정수만 입력할 수 있습니다.\n - 검사항목 : ' + ItsGrid.GetValue('grid4', i, 'STDNM'));
                    return;
                }
                // 2026-12-01 측정 항목은 판정기준 글자를 다시 해석해 기준값·범위·오차·단위를 맞춘 뒤 저장 (해석 안 되면 막음)
                if (ItsGrid.GetValue('grid4', i, 'STDCHKTP') === '02') {
                    var jr = JUDGE_PARSE(ItsGrid.GetValue('grid4', i, 'STDJUDGE'));
                    if (jr.ERROR != '' && !_allowNoParse(ItsGrid.GetValue('grid4', i, 'STDJUDGE'))) {   // 2026-12-16 자주검사는 해석 불가도 저장
                        ItsGrid.SelectRow('grid4', i);
                        ItsMsg.Alert((i + 1) + '행 판정기준을 확인하세요.'
                            + '\n - 검사항목 : ' + ItsGrid.GetValue('grid4', i, 'STDNM')
                            + '\n - 판정기준 : ' + (ItsGrid.GetValue('grid4', i, 'STDJUDGE') || '') + '\n\n' + jr.ERROR);
                        return;
                    }
                }
                _judgeApply(i);

                maria2.AddList('STDCD_LIST', ItsGrid.GetValue('grid4', i, 'STDCD'));   // 신규 줄은 빈값 → 프로시저가 찾거나 새로 등록
                maria2.AddList('STDNM_LIST', $.trim(ItsGrid.GetValue('grid4', i, 'STDNM') || ''));
                maria2.AddList('STDPART_LIST', ItsGrid.GetValue('grid4', i, 'STDPART'));   // 세부항목 저장
                maria2.AddList('PRCDETAIL_LIST', ItsGrid.GetValue('grid4', i, 'PRCDETAIL'));   // 세부항목 저장
                maria2.AddList('FEATURE_LIST', ItsGrid.GetValue('grid4', i, 'FEATURE'));   // 세부항목 저장
                maria2.AddList('STDCHKTP_LIST', ItsGrid.GetValue('grid4', i, 'STDCHKTP'));
                maria2.AddList('STDMACHINE_LIST', ItsGrid.GetValue('grid4', i, 'STDMACHINE'));
                maria2.AddList('STDPOINT_LIST', ItsGrid.GetValue('grid4', i, 'STDPOINT'));
                maria2.AddList('STDCYCLE_LIST', ItsGrid.GetValue('grid4', i, 'STDCYCLE'));
                maria2.AddList('STDVAL_LIST', ItsGrid.GetValue('grid4', i, 'STDVAL'));
                maria2.AddList('STDRANGE_LIST', ItsGrid.GetValue('grid4', i, 'STDRANGE'));
                maria2.AddList('STDMINUS_LIST', ItsGrid.GetValue('grid4', i, 'STDMINUS'));

                maria2.AddList('STDPLUS_LIST', ItsGrid.GetValue('grid4', i, 'STDPLUS'));
                maria2.AddList('STDUNIT_LIST', ItsGrid.GetValue('grid4', i, 'STDUNIT'));
                maria2.AddList('STDJUDGE_LIST', ItsGrid.GetValue('grid4', i, 'STDJUDGE'));
                
                maria2.AddList('REMARK_LIST', ItsGrid.GetValue('grid4', i, 'REMARK'));
                maria2.AddList('SORTNO_LIST', ItsGrid.GetValue('grid4', i, 'SORTNO'));

                maria2.AddList('SAMPLESIZE_LIST', ItsGrid.GetValue('grid4', i, 'SAMPLESIZE'));
                maria2.AddList('LRYN_LIST', 'N');   // L/R 유무는 자주검사 전용
            }
        }
        maria2.CallProc();

        if (maria2.isError) {
            maria2.ShowErrMsg();
            return;
        }

        var REVCD = ItsGrid.GetValue('grid3', ItsGrid.GetCurrentIndex('grid3'), 'REVCD');

        ItsGrid.Setkey('grid3', 'REVCD', REVCD);

        ItsGrid.Event('grid2').onSelect(ItsGrid.GetCurrentIndex('grid2'));
    });
};

// "삭제" 버튼
ItsButton.Event('btn_DEL_DETAIL').onClick = function () {
    ItsMsg.Confirm("검사항목을 삭제하시겠습니까?", function () {
        var maria = new ItsMaria('TQC1001_R03', 'DELETE_MSTRPTREV_DETAIL');
        var deleteList = false; // DB 삭제 대상 존재 여부 체크용

        var REVCD = ItsGrid.GetValue('grid3', ItsGrid.GetCurrentIndex('grid3'), 'REVCD');

        // 삭제할 행 인덱스들을 저장 (반복 중 삭제하면 인덱스 꼬이기 때문)
        var rowsToDelete = [];

        for (var i = 0; i < ItsGrid.Length('grid4'); i++) {
            if (ItsGrid.IsChecked('grid4', i)) {
                var rowREVCD = ItsGrid.GetValue('grid4', i, 'REVCD');
                var rowSTDCD = ItsGrid.GetValue('grid4', i, 'STDCD');
                var rowSTDPART = ItsGrid.GetValue('grid4', i, 'STDPART');
                var rowPRCDETAIL = ItsGrid.GetValue('grid4', i, 'PRCDETAIL');

                if (rowREVCD && rowSTDCD) {
                    // DB 삭제 대상
                    maria.AddList('REVCD_LIST', rowREVCD);
                    maria.AddList('STDCD_LIST', rowSTDCD);
                    maria.AddList('STDPART_LIST', rowSTDPART);
                    maria.AddList('PRCDETAIL_LIST', rowPRCDETAIL);
                    deleteList = true;
                }

                // 무조건 화면에서도 삭제할 행으로 기록
                rowsToDelete.push(i);
            }
        }

        // DB 삭제 실행
        if (deleteList) {
            maria.AddParam('REVCD', REVCD);
            maria.CallProc();

            if (maria.isError) {
                maria.ShowErrMsg();
                return;
            }
        }

        // 화면에서 해당 행 삭제 (뒤에서부터 해야 인덱스 안 꼬임)
        for (var j = rowsToDelete.length - 1; j >= 0; j--) {
            ItsGrid.RemoveRow('grid4', rowsToDelete[j]);
        }
    });
}; 


/*********************************************************************************************************************************************************************************/
 //검사항목복사 팝업 오픈
ItsButton.Event('btn_COPY_POP').onClick = function () {
    if (ItsGrid.Length('grid3') > 0) {
        ItsCombo.SetValue('cmb_STDTP_COPYSTD', STDTP_FIX);
     
        ItsGrid.Clear('grid2_COPY');
        ItsGrid.Clear('grid3_COPY');
        ItsGrid.Clear('grid4_COPY');

        var maria = new ItsMaria('TQC1001_R03', 'LIST_MSTITEM_COPY');

        maria.AddParam('STDTP', STDTP_FIX);
        maria.AddParam('REVCD', ItsGrid.GetValue('grid3', ItsGrid.GetCurrentIndex('grid3'), 'REVCD'));
        maria.CallProc();

        if (maria.isError) {
            maria.ShowErrMsg();
            return;
        }

        ItsGrid.SetStore('grid2_COPY', maria.store);

        ItsPop.Open('pop_COPYSTD');

        //ItsGrid.Get('grid_STD').autoSizeColumns();
    }
}

// 품목 선택시 - 검사리비전 조회 (검사항목복사 팝업)
ItsGrid.Event('grid2_COPY').onSelect = function (rowIndex, field) {
    // 검사리비전 조회 
    var maria = new ItsMaria('TQC1001_R03 ', 'LIST_RPTREV');
    var STDTP = ItsCombo.GetValue('cmb_STDTP_COPYSTD');
    maria.AddParam('STDTP', STDTP);
    maria.AddParam('ITEMID', ItsGrid.GetValue('grid2_COPY', rowIndex, 'ITEMID'));
    if (STDTP == 'INTEST' || STDTP == 'OUTTEST') {
        ItsGrid.Get('grid4_COPY').columns[ItsGrid.$colIndex('grid4_COPY', 'STDPART')].visible = false;
        ItsGrid.Get('grid4_COPY').columns[ItsGrid.$colIndex('grid4_COPY', 'STDPART')].visible = false;
    }
    else {
        ItsGrid.Get('grid4_COPY').columns[ItsGrid.$colIndex('grid4_COPY', 'STDPART')].visible = true;
        ItsGrid.Get('grid4_COPY').columns[ItsGrid.$colIndex('grid4_COPY', 'STDPART')].visible = true;
    }


    maria.CallProc();

    if (maria.isError) {
        maria.ShowErrMsg();
        return;
    }

    ItsGrid.SetStore('grid3_COPY', maria.store.YnToBool('USEYN'));
    //ItsGrid.Get('grid_rev').autoSizeColumns();
};

// 리비전 선택시 -  검사항목리스트 조회 (검사항목복사 팝업)
ItsGrid.Event('grid3_COPY').onSelect = function (rowIndex, field) {
    // 검사항목 리스트 조회 
    var STDTP = ItsCombo.GetValue('cmb_STDTP_COPYSTD');
    var maria = new ItsMaria('TQC1001_R03 ', 'LIST_MSTRPTREV_DETAIL');
    
    maria.AddParam('STDTP', STDTP);
    maria.AddParam('REVCD', ItsGrid.GetValue('grid3_COPY', rowIndex, 'REVCD'));

    maria.CallProc();

    if (maria.isError) {
        maria.ShowErrMsg();
        return;
    }

    ItsGrid.SetStore('grid4_COPY', maria.store);
    //ItsGrid.Get('grid_detail').autoSizeColumns();
};

// 검사항목 추가
ItsButton.Event('btn_COPYSTD').onClick = function () {
    var indx = ItsGrid.Length('grid4');

    for (var i = 0; i < ItsGrid.Length('grid4_COPY'); i++) {
        if (ItsGrid.IsChecked('grid4_COPY', i)) {
            var data = ItsGrid.GetRowData('grid4_COPY', i);
            // 2026-12-17 원본 품목의 리비전 코드를 지움 (남아 있으면 저장 전 삭제 때 DB 삭제 대상으로 보여 지금 리비전의 같은 항목이 지워졌음)
            //   행추가·엑셀 줄과 같이 새 줄로 표시 (저장 전에는 검사항목 이름을 고칠 수 있음)
            data.REVCD = '';
            data.NEWYN = 'Y';

            ItsGrid.AddRow('grid4', indx, data);
            var sortNo = 1;
            if (indx - 1 >= 0) {
                sortNo = ItsGrid.GetValue('grid4', indx - 1, 'SORTNO') + 1;
            }
            ItsGrid.SetValue('grid4', indx, 'SORTNO', sortNo);
            indx = ItsGrid.Length('grid4');
        }
    }

    _judgeRefreshAll();
    ItsPop.Close('pop_COPYSTD');
}

///*********************************************************************************************************************************************************************************/
// 2026-12-01 판정기준 글자나 검사방법이 바뀌면 다시 해석 (기준값·범위·오차는 숨김 칸이라 직접 고치지 않음)
//   (전에는 범위 선택에 따라 기준값·오차를 정리하던 코드가 있었으나 범위를 글자에서 해석하므로 뺐음)
ItsGrid.Event('grid4').onChanged = function (rowIndex, field) {
    if (_judgeSetting) return;   // 해석 결과를 넣을 때는 건너뜀
    _xlsErrClear(rowIndex, field);   // 엑셀 올리기 문제 표시는 그 칸을 고치면 지움
    if (field == 'STDNM') { _stdNameApply(rowIndex); return; }   // 새 줄 검사항목 이름 → 등록된 항목 연결 또는 신규
    if (field != 'STDJUDGE' && field != 'STDCHKTP') return;

    _judgeApply(rowIndex);
};

///*********************************************************************************************************************************************************************************/
// 2026-12-03 리비전 도면 이미지 팝업 (리비전당 1장, MSTRPTREV_IMAGE). 검사항목별 이미지 팝업은 뺐음
var drawRev = { REVCD: '', ROWINDEX: -1 };   // 팝업이 열려 있는 리비전

function _openDraw(rowIndex) {
    drawRev = { REVCD: ItsGrid.GetValue('grid3', rowIndex, 'REVCD'), ROWINDEX: rowIndex };
    if (!drawRev.REVCD) {
        ItsMsg.Alert('리비전을 선택하세요.');
        return;
    }

    // 선택된 검사구분·품목·리비전 표시
    var i2 = ItsGrid.GetCurrentIndex('grid2');
    ItsText.SetValue('txt_STDTP_DRAW', STDTP_FIX_NM);   // 출고검사 고정
    ItsText.SetValue('txt_ITEM_DRAW', (ItsGrid.GetValue('grid2', i2, 'ITEMCD') || '') + ' / ' + (ItsGrid.GetValue('grid2', i2, 'ITEMNM') || ''));
    ItsText.SetValue('txt_REVNUM_DRAW', ItsGrid.GetValue('grid3', rowIndex, 'REVNUM'));
    ItsFileManager.Clear('file_DRAW');
    if (!_loadDraw()) return;
    ItsPop.Open('pop_DRAW');
}

// 도면 조회 → 미리보기, 리비전 그리드 도면파일명 갱신
function _loadDraw() {
    var maria = new ItsMaria('TQC1001_R03', 'LIST_DRAW');
    maria.AddParam('REVCD', drawRev.REVCD);
    maria.CallProc();

    if (maria.isError) {
        maria.ShowErrMsg();
        return false;
    }

    ItsImage.Clear('img_DRAW');
    var fileName = '';
    if (maria.store.Length() > 0) {
        ItsImage.SetImage('img_DRAW', maria.store.data[0].FILEURL);
        fileName = maria.store.data[0].FILENAME || '';
    }
    $('#img_DRAW').css('visibility', fileName == '' ? 'hidden' : 'visible');   // 도면 없으면 깨진 이미지 아이콘 숨김
    ItsGrid.SetValue('grid3', drawRev.ROWINDEX, 'DRAWFILENAME', fileName);
    return true;
}

// [도면 등록] : 파일 선택 창 → 고르면 바로 업로드·등록 (있던 도면은 바뀜). 파일 선택 컨트롤(file_DRAW)은 숨김
ItsButton.Event('btn_DRAW_SAVE').onClick = function () {
    ItsFileManager.Clear('file_DRAW');
    document.getElementById('file_DRAWex_filename').click();
};

ItsFileManager.Event('file_DRAW').onFileChange = function (id) {
    if (!ItsFileManager.IsFileChanged(id)) return;   // 취소
    ItsFileManager.Upload(id);
};

ItsFileManager.Event('file_DRAW').onUpload = function (id, fileKey) {
    var maria = new ItsMaria('TQC1001_R03', 'SAVE_DRAW');
    maria.AddParam('REVCD', drawRev.REVCD);
    maria.AddParam('FILEKEY', fileKey);
    maria.CallProc();

    if (maria.isError) {
        maria.ShowErrMsg();
        return;
    }

    ItsFileManager.Clear('file_DRAW');
    _loadDraw();
    ItsMsg.Toast('도면이 등록되었습니다.');
};

// [도면 삭제]
ItsButton.Event('btn_DRAW_DEL').onClick = function () {
    if ((ItsGrid.GetValue('grid3', drawRev.ROWINDEX, 'DRAWFILENAME') || '') == '') {
        ItsMsg.Alert('등록된 도면이 없습니다.');
        return;
    }

    ItsMsg.Confirm('도면을 삭제하시겠습니까?', function () {
        var maria = new ItsMaria('TQC1001_R03', 'DEL_DRAW');
        maria.AddParam('REVCD', drawRev.REVCD);
        maria.CallProc();

        if (maria.isError) {
            maria.ShowErrMsg();
            return;
        }

        ItsFileManager.Clear('file_DRAW');
        _loadDraw();
        ItsMsg.Toast('삭제되었습니다.');
    });
};

///*********************************************************************************************************************************************************************************/
// 리비전 그리드 버튼 (도면). 기준서 인쇄는 자주검사(R02) 전용이라 이 화면에는 없음
ItsGrid.Event('grid3').onButtonClick = function (rowIndex, field) {
    if (field == 'POP_DRAW') {   // 2026-12-03 도면 이미지
        _openDraw(rowIndex);
        return;
    }
};

///*********************************************************************************************************************************************************************************/
// 2026-11-26 엑셀로 검사항목 리스트 올리기
//   양식은 "엑셀 양식" 버튼으로 받는다 (첫 시트 = 입력, 둘째 시트 = 콤보 입력값 안내).
//   검사항목이 등록된 출고검사 항목과 같으면(_stdKey) 비워 둔 칸은 등록된 값을 쓰고, 없는 이름은 신규 줄로 올린다 (검사방법 필수, 저장할 때 자동 등록).
//   엑셀에서 읽은 줄은 grid4 에 추가만 하고, 확인한 뒤 기존 "저장" 버튼으로 저장한다.
//   2026-12-01 기준값·범위·오차 열을 빼고 판정기준 글자만 적는다 (측정 항목은 화면 입력과 같이 JUDGE_PARSE 로 해석)
//   세부항목·세부공정·특성은 자주검사 전용이라 양식에서 뺌 (빈값으로 저장)
var XLS_HEAD = ['검사항목', '검사방법', '측정기기', '측정부위', '검사주기', '단위', '판정기준', '시료수', '정렬순서', '비고'];
var XLS_FIELD = ['STDNM', 'STDCHKTP', 'STDMACHINE', 'STDPOINT', 'STDCYCLE', 'STDUNIT', 'STDJUDGE', 'SAMPLESIZE', 'SORTNO', 'REMARK'];
var XLS_COMBO = ['STDCHKTP', 'STDMACHINE', 'STDPOINT', 'STDCYCLE', 'STDUNIT'];   // 이름 또는 코드로 적을 수 있는 칸
var XLS_NUM = ['SAMPLESIZE', 'SORTNO'];

// 콤보 칸의 (코드, 이름) 목록
function _xlsOptions(field) {
    var col = ItsGrid.Get('grid4').columns[ItsGrid.$colIndex('grid4', field)];
    var list = (col && col.dataMap && col.dataMap._originData) ? col.dataMap._originData : [];
    // 2026-12-03 이름 = Label (콤보 데이터는 Label, Value 순서라 두 번째 칸은 코드였음 → 단위 'ø' 등이 공통코드에 없다고 막히던 결함)
    return list.map(function (d) { return { code: d['Value'], name: d['Label'] !== undefined ? d['Label'] : d[Object.keys(d)[0]] }; });
}

// 엑셀 양식 내려받기
ItsButton.Event('btn_XLS_TEMPLATE').onClick = function () {
    var wb = XLSX.utils.book_new();

    var guide = [XLS_HEAD.slice(), ['외경', '측정', '', '', '', '', '82 ±0.05', 1, 1, '']];
    XLSX.utils.book_append_sheet(wb, XLSX.utils.aoa_to_sheet(guide), '입력');

    var info = [['칸', '입력할 수 있는 값 (이름 또는 코드)']];
    info.push(['검사항목', '필수. 등록된 출고검사 항목과 이름이 같으면(공백·대소문자 무시) 그 항목, 없으면 새 항목으로 저장할 때 자동 등록된다.']);
    info.push(['비워 둔 칸', '등록된 항목이면 등록된 값을 쓴다. 새 항목은 검사방법 필수. 시료수는 1, 정렬순서는 맨 뒤 순번.']);
    info.push(['판정기준', '측정 항목은 필수. 82 ±0.05 / 82 +0.086/+0.051 / 81.9~82.1 / 2.5 이하(최대) / 2.5 이내 / 30 이상 / 30 최소 / 5. 단위를 적으면(예: 82 ±0.05mm) 그 단위를 쓴다. 관능 항목은 설명 글자.']);
    info.push(['시료수', '1 ~ 10 정수']);
    for (var i = 0; i < XLS_COMBO.length; i++) {
        var f = XLS_COMBO[i];
        var opts = _xlsOptions(f);
        info.push([XLS_HEAD[XLS_FIELD.indexOf(f)], opts.map(function (o) { return o.name + '(' + o.code + ')'; }).join(', ')]);
    }
    var ws2 = XLSX.utils.aoa_to_sheet(info);
    ws2['!cols'] = [{ wch: 12 }, { wch: 120 }];
    XLSX.utils.book_append_sheet(wb, ws2, '입력값 안내');

    // XLSX.writeFile 은 브라우저에서 파일 저장 도구(FileSaver)가 없으면 오류가 나서 Blob 으로 직접 내려받는다
    var out = XLSX.write(wb, { bookType: 'xlsx', type: 'array' });
    var blob = new Blob([out], { type: 'application/octet-stream' });
    if (window.navigator.msSaveOrOpenBlob) {
        window.navigator.msSaveOrOpenBlob(blob, '검사기준_업로드양식.xlsx');
    } else {
        var url = URL.createObjectURL(blob);
        var link = document.createElement('a');
        link.href = url;
        link.download = '검사기준_업로드양식.xlsx';
        document.body.appendChild(link);
        link.click();
        document.body.removeChild(link);
        setTimeout(function () { URL.revokeObjectURL(url); }, 1000);
    }
};

// 엑셀 올리기: 파일 선택 창
ItsButton.Event('btn_XLS_UPLOAD').onClick = function () {
    if (ItsGrid.Length('grid3') < 1 || ItsGrid.GetCurrentIndex('grid3') < 0) {
        ItsMsg.Alert('리비전을 선택하세요.');
        return;
    }
    $('#file_XLS').val('').trigger('click');
};

$(function () {
    $('#file_XLS').change(function () { _readStdExcel(this); });
});

function _xlsText(v) { return v === undefined || v === null ? '' : String(v).trim(); }

function _readStdExcel(fileInput) {
    if (fileInput.files.length == 0) return;

    var reader = new FileReader();
    reader.onload = function (evt) {
        try {
            _applyStdExcel(XLSX.read(new Uint8Array(evt.target.result), { type: 'array' }));
        } catch (e) {
            ItsMsg.Alert(e.message || '엑셀 파일을 읽지 못했습니다.');
        }
    };
    reader.readAsArrayBuffer(fileInput.files[0]);
}

function _applyStdExcel(workbook) {
    var ws = workbook.Sheets[workbook.SheetNames[0]];
    var aoa = XLSX.utils.sheet_to_json(ws, { header: 1, defval: '', raw: true });

    // 머리글 줄 찾기 ('검사항목' 이 있는 첫 줄)
    var hr = -1;
    for (var r = 0; r < aoa.length && hr < 0; r++) {
        for (var c = 0; c < aoa[r].length; c++) {
            if (_xlsText(aoa[r][c]) == '검사항목') { hr = r; break; }
        }
    }
    if (hr < 0) throw new Error("엑셀에서 '검사항목' 머리글을 찾지 못했습니다.\n'엑셀 양식' 버튼으로 받은 양식을 쓰세요.");

    var col = {};   // 필드 → 엑셀 열 번호
    for (var c = 0; c < aoa[hr].length; c++) {
        var idx = XLS_HEAD.indexOf(_xlsText(aoa[hr][c]));
        if (idx > -1) col[XLS_FIELD[idx]] = c;
    }

    // 등록된 출고검사 항목 (행추가 입력과 같은 목록, 같은 항목 판단도 같음 : _stdKey)
    if (!_loadStdMaster()) return;

    var opts = {};
    XLS_COMBO.forEach(function (f) { opts[f] = _xlsOptions(f); });

    // 중복 검사용 항목 키 : 등록된 항목은 STDCD, 신규는 'NEW:' + 비교용 이름
    var _itemKey = function (stdcd, stdnm) {
        if ($.trim(stdcd || '') != '') return String(stdcd);
        var hit = _stdMaster.byKey[_stdKey(stdnm)];
        return hit ? String(hit.STDCD) : 'NEW:' + _stdKey(stdnm);
    };

    // 같은 검사항목 묶음 : 키 → { name, rows: [그리드 행 번호], items: [줄], issue }
    //   (저장 시 검사항목+세부항목+세부공정 중복 불가. 이미 그리드에 있는 줄도 넣어 둠)
    var used = {};
    var grid4 = ItsGrid.Get('grid4');
    for (var g = 0; g < ItsGrid.Length('grid4'); g++) {
        var gk = _itemKey(ItsGrid.GetValue('grid4', g, 'STDCD'), ItsGrid.GetValue('grid4', g, 'STDNM')) + '|' + (ItsGrid.GetValue('grid4', g, 'STDPART') || '') + '|' + (ItsGrid.GetValue('grid4', g, 'PRCDETAIL') || '');
        if (!used[gk]) used[gk] = { name: ItsGrid.GetValue('grid4', g, 'STDNM') || '', rows: [], items: [], issue: null };
        used[gk].rows.push(g + 1);
        used[gk].items.push(grid4.rows[g].dataItem);
    }

    // 2026-12-17 문제가 있어도 모든 줄을 그리드에 넣고, 문제 칸은 빨간 배경(XLSERR)·툴팁(XLSMSG)으로 표시해 화면에서 고치게 함
    //   (전에는 한 곳이라도 틀리면 한 줄도 올리지 않았음). 저장할 때는 [저장] 버튼 검사가 그대로 막음
    //   검사항목 이름이 빈 줄만 넣지 않음
    //   안내창 : 빨간 '줄' 수로 세고, 문제마다 한 줄 "행 칸 : 무엇이 문제 → 어떻게" (같은 이름은 관련 행을 모두 한 줄로)
    var startIndex = ItsGrid.Length('grid4');   // 엑셀 첫 줄이 들어갈 그리드 위치
    var skipped = [], issues = [], newRows = [], badRows = {};
    var chktpNames = opts['STDCHKTP'].map(function (o) { return o.name; }).join('·');

    for (var r = hr + 1; r < aoa.length; r++) {
        var line = aoa[r];
        var cell = function (f) { return col[f] === undefined ? '' : _xlsText(line[col[f]]); };
        if (cell('STDNM') == '') {
            var any = false;
            for (var k = 0; k < line.length; k++) { if (_xlsText(line[k]) != '') any = true; }
            if (any) skipped.push('엑셀 ' + (r + 1) + '행');
            continue;
        }
        var gRow = startIndex + newRows.length + 1;   // 이 줄이 들어갈 그리드 행 번호 (1부터)
        // 문제 하나 : 칸 표시·툴팁(msg) + 안내창 한 줄 (msg → fix)
        var note = function (field, msg, fix) {
            _xlsErrMark(data, field, msg);
            badRows[gRow] = true;
            issues.push({ text: gRow + '행 ' + XLS_HEAD[XLS_FIELD.indexOf(field)] + ' : ' + msg + (fix ? ' → ' + fix : '') });
        };

        // 등록된 항목이면 그 항목(비워 둔 칸은 등록된 값), 없으면 신규 (저장할 때 자동 등록)
        var std = _stdMaster.byKey[_stdKey(cell('STDNM'))];
        var data = std ? {
            STDCD: std.STDCD, STDNM: std.STDNM, STDPART: '', FEATURE: '', PRCDETAIL: '',
            STDCHKTP: std.STDCHKTP, STDMACHINE: std.STDMACHINE, STDPOINT: std.STDPOINT, STDCYCLE: std.STDCYCLE,
            STDUNIT: std.STDUNIT, STDRANGE: std.STDRANGE, STDJUDGE: std.STDJUDGE, REMARK: std.REMARK,
            STDVAL: '', STDMINUS: '', STDPLUS: '', SAMPLESIZE: '', SORTNO: ''
        } : {
            STDCD: '', STDNM: cell('STDNM'), STDPART: '', FEATURE: '', PRCDETAIL: '',
            STDCHKTP: '', STDMACHINE: '', STDPOINT: '', STDCYCLE: '',
            STDUNIT: '', STDRANGE: '', STDJUDGE: '', REMARK: '',
            STDVAL: '', STDMINUS: '', STDPLUS: '', SAMPLESIZE: '', SORTNO: ''
        };
        data.isRowCheck = true;
        data.NEWYN = 'Y';
        data.REVCD = '';
        data.XLSERR = '';
        data.XLSMSG = '';

        // 콤보 칸 : 목록에 없는 값은 비우고 표시
        XLS_COMBO.forEach(function (f) {
            var v = cell(f);
            if (v == '') return;
            var hit = null;
            opts[f].forEach(function (o) { if (o.name == v || o.code == v) hit = o; });
            if (hit == null && opts[f].length > 0) {
                data[f] = '';
                note(f, "'" + v + "' 는 목록에 없습니다", '목록에서 고르세요.');
            } else {
                data[f] = hit == null ? v : hit.code;
            }
        });

        // 숫자 칸 : 시료수가 숫자가 아니면 비우고 표시 (저장할 때 막힘). 정렬순서가 숫자가 아니면 아래에서 순번으로 넣음
        XLS_NUM.forEach(function (f) {
            var v = cell(f);
            if (v == '') return;
            var n = Number(v.replace(/,/g, ''));
            if (isNaN(n)) {
                if (f == 'SAMPLESIZE') note(f, "'" + v + "' 는 숫자가 아닙니다", '1~10 정수로 고치세요.');
            } else {
                data[f] = n;
            }
        });
        if (cell('STDJUDGE') != '') data.STDJUDGE = cell('STDJUDGE');
        if (cell('REMARK') != '') data.REMARK = cell('REMARK');

        if (data.STDCHKTP == '') note('STDCHKTP', '비어 있습니다', (chktpNames != '' ? chktpNames + ' 중 ' : '') + '고르세요.');

        // 저장 화면 검사와 같은 규칙 (비워 둔 시료수는 1)
        if (data.SAMPLESIZE === '' && cell('SAMPLESIZE') == '') data.SAMPLESIZE = 1;
        if (data.SAMPLESIZE !== '' && (data.SAMPLESIZE < 1 || data.SAMPLESIZE > 10 || data.SAMPLESIZE !== Math.floor(data.SAMPLESIZE))) {
            note('SAMPLESIZE', "'" + data.SAMPLESIZE + "' 는 쓸 수 없습니다", '1~10 정수로 고치세요.');
        }

        // 2026-12-01 측정 항목은 판정기준 글자를 해석해 기준값·범위·오차·단위를 채움 (해석 안 되면 글자는 두고 표시, 판정범위 칸에 '확인' 표시)
        if (data.STDCHKTP == '02') {
            var jr = JUDGE_PARSE(data.STDJUDGE);
            if (jr.ERROR != '') {
                data.STDRANGE = ''; data.STDVAL = 0; data.STDMINUS = 0; data.STDPLUS = 0;
                note('STDJUDGE', '읽을 수 없는 형식입니다 (' + jr.SHORT + ')', '예) 82 ±0.05, 2.5 이하');
            } else {
                data.STDRANGE = jr.STDRANGE; data.STDVAL = jr.STDVAL; data.STDMINUS = jr.STDMINUS; data.STDPLUS = jr.STDPLUS;
                if (jr.STDUNIT != '') data.STDUNIT = jr.STDUNIT;
            }
        } else {
            data.STDVAL = 0; data.STDMINUS = 0; data.STDPLUS = 0;
        }

        // 같은 검사항목 : 이미 그리드에 있거나 엑셀 안에서 나왔으면 같은 묶음에 넣음 (두 줄 이상이면 아래에서 모두 표시)
        var key = _itemKey(data.STDCD, data.STDNM) + '|' + data.STDPART + '|' + data.PRCDETAIL;
        if (!used[key]) used[key] = { name: data.STDNM, rows: [], items: [], issue: null };
        used[key].rows.push(gRow);
        used[key].items.push(data);
        if (used[key].rows.length >= 2 && !used[key].issue) {   // 처음 겹친 자리에 안내 한 줄 (글은 아래에서 채움). 그리드에 이미 겹친 줄만 있던 묶음은 엑셀 줄이 들어올 때 만듦
            used[key].issue = { text: '' };
            issues.push(used[key].issue);
        }

        newRows.push(data);
    }

    if (newRows.length == 0) {
        ItsMsg.Alert('올릴 줄이 없습니다.' + (skipped.length > 0 ? '\n(검사항목이 빈 줄 : ' + skipped.join(', ') + ')' : ''));
        return;
    }

    // 같은 이름 묶음 : 관련 행 모두 검사항목 칸 표시, 툴팁은 "N행과 이름이 같습니다", 안내는 한 줄
    Object.keys(used).forEach(function (k) {
        var grp = used[k];
        if (grp.rows.length < 2 || !grp.issue) return;   // 엑셀 줄이 끼지 않은 묶음(그리드 안에서만 겹침)은 건드리지 않음 (저장할 때 막힘)
        grp.issue.text = grp.rows.join('행, ') + '행 : 검사항목 이름이 같습니다 (' + grp.name + ') → 한 줄의 이름을 바꾸거나 지우세요.';
        grp.items.forEach(function (item, i) {
            var others = grp.rows.filter(function (n, j) { return j != i; });
            var old = _xlsMsgGet(item); delete old['STDNM']; item.XLSMSG = JSON.stringify(old);   // 앞서 올린 줄의 지난 중복 안내는 새로 씀
            _xlsErrMark(item, 'STDNM', others.join('행, ') + '행과 이름이 같습니다 (' + grp.name + ')');
            badRows[grp.rows[i]] = true;
        });
    });

    var indx = startIndex;
    var sortNo = indx > 0 ? (Number(ItsGrid.GetValue('grid4', indx - 1, 'SORTNO')) || 0) : 0;
    for (var n = 0; n < newRows.length; n++) {
        if (newRows[n].SORTNO === '') newRows[n].SORTNO = ++sortNo; else sortNo = Math.max(sortNo, newRows[n].SORTNO);
        ItsGrid.AddRow('grid4', indx, newRows[n]);
        indx = ItsGrid.Length('grid4');
    }

    _judgeRefreshAll();
    ItsGrid.Get('grid4').invalidate();   // 빨간 칸 표시

    var badCount = Object.keys(badRows).length;
    var msg = newRows.length + '줄을 추가했습니다. ' + (badCount > 0 ? '빨간 줄 ' + badCount + '개를 고친 뒤 저장하세요.' : '확인한 뒤 저장하세요.');
    if (issues.length > 0) {
        msg += '\n\n' + issues.slice(0, 12).map(function (s) { return ' · ' + s.text; }).join('\n')
            + (issues.length > 12 ? '\n ... 외 ' + (issues.length - 12) + '건 (빨간 칸에 마우스를 올리면 이유가 보입니다)' : '');
    }
    if (skipped.length > 0) msg += '\n\n검사항목이 빈 줄은 넣지 않았습니다 : ' + skipped.join(', ');
    ItsMsg.Alert(msg);
}

// 엑셀 올리기 문제 표시 : 줄(item)의 칸(field)을 빨간 표시하고 이유(msg)를 툴팁으로
function _xlsMsgGet(item) {
    try { return item && item.XLSMSG ? JSON.parse(item.XLSMSG) : {}; } catch (e) { return {}; }
}
function _xlsErrMark(item, field, msg) {
    if (!item) return;
    var err = item.XLSERR ? String(item.XLSERR) : ',';
    if (err.indexOf(',' + field + ',') < 0) item.XLSERR = err + field + ',';
    var m = _xlsMsgGet(item);
    m[field] = m[field] ? m[field] + ' / ' + msg : msg;
    item.XLSMSG = JSON.stringify(m);
}

// 엑셀 올리기 문제 표시 지우기 (그 칸을 고쳤을 때)
function _xlsErrClear(rowIndex, field) {
    var g = ItsGrid.Get('grid4');
    var item = g.rows[rowIndex] ? g.rows[rowIndex].dataItem : null;
    if (!item || !item.XLSERR) return;
    item.XLSERR = String(item.XLSERR).replace(',' + field + ',', ',');
    if (item.XLSERR == ',') item.XLSERR = '';
    var m = _xlsMsgGet(item);
    delete m[field];
    item.XLSMSG = JSON.stringify(m);
    g.invalidate();
}
