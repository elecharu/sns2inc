/// <reference path="../../Script/reference.js" />

/* 페이지 로드 시 수행 */
// 2026-12-17 이 화면은 자주검사(PRCTEST)만 관리 (생산팀). 출하검사는 TQC1001_R03 (품질팀)
//   검사구분 그리드(grid1)는 뺐고, 조회조건 검사구분 콤보를 자주검사로 고정·수정 불가
var STDTP_FIX = 'PRCTEST';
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
        column.create("검사항목", "STDNM", { width: 100}),
        column.create("세부항목", "STDPART", { width: 100, readOnly: false }),
        column.create("세부공정", "PRCDETAIL", { width: 100, columnType: enumColumnTypes.combo, gpcd: 'PRCDETAIL', readOnly: false, align: 'center' }),
        column.create("특성", "FEATURE", { width: 100, readOnly: false, align: 'center' }),
        column.create("검사방법", "STDCHKTP", { width: 100, columnType: enumColumnTypes.combo, gpcd: 'STDCHKTP', readOnly: false, align: 'center'}),
        column.create("점검구분", "STDINPUTTP", { width: 80, columnType: enumColumnTypes.combo, gpcd: 'STDINPUTTP', readOnly: false, align: 'center' }),   // 2026-12-17 검사값 입력 방식 01 숫자 / 02 OK/NG (태블릿·현장 입력, 판정기준 해석은 이 값으로)
        column.create("측정기기", "STDMACHINE", { width: 100, columnType: enumColumnTypes.combo, gpcd: 'STDMACHINE', readOnly: false, align: 'center'}),
        column.create("측정부위", "STDPOINT", { width: 100, columnType: enumColumnTypes.combo, gpcd: 'STDPOINT', readOnly: false, align: 'center' }),
        column.create("검사주기", "STDCYCLE", { width: 100, columnType: enumColumnTypes.combo, gpcd: 'STDCYCLE', readOnly: false, align: 'center' }),
        column.create('L/R 유무', 'LRYN', { width: 70, columnType: enumColumnTypes.check, readOnly: false }),   // 2026-11-26 자주검사만 표시. 체크 = 검사값 Left·Right 둘 다 입력
        // 2026-12-01 판정기준 글자 입력: 측정 항목은 판정기준(STDJUDGE) 글자를 해석(JUDGE_PARSE)해 기준값·범위·오차(숨김)에 넣고 판정범위를 보여준다
        //   기준값·범위·오차는 지금처럼 저장 (자주검사·출하검사·SPC 등 다른 화면은 이 값으로 판정·표시)
        column.band('판정기준', {}, [
            column.create('판정기준', 'STDJUDGE', { width: 220, readOnly: false, multiLine: true }),
            column.create("단위", "STDUNIT", { width: 60, columnType: enumColumnTypes.combo, gpcd: 'STDUNIT', align: 'center' }),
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

    /*********************************************************************************************************************************************************************************/
    // 추가 팝업 그리드
    ItsGrid.Create('grid_STD', { isCheckBoxGrid: true }, [
        column.create("검사항목코드", "STDCD", { width: 100, hidden: true }),
        column.create("검사항목", "STDNM", { width: 100 }),
        column.create("검사방법", "STDCHKTP", { width: 100, columnType: enumColumnTypes.combo, gpcd: 'STDCHKTP', align: 'center' }),
        column.create("측정기기", "STDMACHINE", { width: 100, columnType: enumColumnTypes.combo, gpcd: 'STDMACHINE', align: 'center' }),
        column.create("측정부위", "STDPOINT", { width: 100, columnType: enumColumnTypes.combo, gpcd: 'STDPOINT', align: 'center' }),
        column.create("검사주기", "STDCYCLE", { width: 100, columnType: enumColumnTypes.combo, gpcd: 'STDCYCLE', align: 'center' }),
        column.band('판정기준', {}, [
            column.create("단위", "STDUNIT", { width: 60, columnType: enumColumnTypes.combo, gpcd: 'STDUNIT', align: 'center' }),
            column.create('범위', 'STDRANGE', { width: 60, columnType: enumColumnTypes.combo, gpcd: 'STDRANGE', align: 'center' }),
            column.create('판정기준', 'STDJUDGE', { width: 200 }),
        ]),
        column.create('시료수', 'SAMPLESIZE', { width: 60, columnType: enumColumnTypes.number, decimalPrecision: 2 }),
        column.create('비고', 'REMARK', { width: 100 }),
        column.split()
    ]);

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

    // 2026-12-17 검사방법·측정기기·측정부위·검사주기 목록 칸 맨 아래 "목록 관리…" → 이 화면에서 목록 추가·수정·삭제 (TQC1001_CODE.js)
    //   단위 칸은 판정기준 글자에서 정해져 직접 고르지 않으므로 출하검사 기준관리(R03)에서 관리 (목록은 여기도 같이 새로 읽음)
    CODE_MNG_INIT('grid4', ['grid_STD', 'grid4_COPY']);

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
//   2026-12-17 검사구분 그리드(grid1)를 빼서 조회하면 바로 자주검사 품목 목록 (검사구분은 조회조건 cmb_STDTP = PRCTEST)
ItsButton.EventSearch = function () {
    _fixStdTp();   // 초기화 버튼 등으로 바뀌어도 자주검사로

    ItsGrid.Clear('grid2');
    ItsGrid.Clear('grid3');
    ItsGrid.Clear('grid4');
    // 품목 조회
    var maria = new ItsMaria('TQC1001_R02 ', 'LIST_MSTITEM');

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
    var maria = new ItsMaria('TQC1001_R02', 'LIST_RPTREV');

    maria.AddParam('STDTP', STDTP_FIX);
    maria.AddParam('ITEMID', ItsGrid.GetValue('grid2', ItsGrid.GetCurrentIndex('grid2'), 'ITEMID'));

    maria.CallProc();

    if (maria.isError) {
        maria.ShowErrMsg();
        return;
    }

    ItsButton.Show('btn_COPY_POP');
    ItsButton.Show('btn_ADD_POP');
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

    var maria = new ItsMaria('TQC1001_R02 ', 'LIST_MSTRPTREV_DETAIL');
    maria.AddParam('REVCD', ItsGrid.GetValue('grid3', rowIndex, 'REVCD'));

    maria.CallProc();
    if (maria.isError) {
        maria.ShowErrMsg();
        return;
    }

    ItsGrid.SetStore('grid4', maria.store.YnToBool('LRYN'));
    _judgeRefreshAll();

    // 2026-11-26 L/R 유무 열은 자주검사(PRCTEST)일 때만 보인다
    var _stdtp = STDTP_FIX;
    ItsGrid.Get('grid4').columns[ItsGrid.$colIndex('grid4', 'LRYN')].visible = (_stdtp == 'PRCTEST');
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
    if (ItsGrid.GetValue('grid4', rowIndex, 'STDINPUTTP') === '01') {   // 2026-12-17 점검구분 숫자 (전: 검사방법 측정)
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

        if (ItsGrid.GetValue('grid4', i, 'STDINPUTTP') !== '01') {   // 2026-12-17 점검구분 숫자만 해석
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
        var maria2 = new ItsMaria('TQC1001_R02', 'RENEW_REV');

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
        ItsGrid.Event('grid2').onSelect(ItsGrid.GetCurrentIndex('grid_MSTITEM'));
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
        var maria = new ItsMaria('TQC1001_R02', 'UPDATE_REV');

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
    var maria = new ItsMaria('TQC1001_R02 ', 'DEL_REV');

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
// 추가(팝업) 버튼
ItsButton.Event('btn_ADD_POP').onClick = function () {

    if (ItsGrid.Length('grid3') > 0) {
        ItsCombo.SetValue('cmb_STDTP_ADDSTD', STDTP_FIX);
        ItsText.SetValue('txt_ITEMID_ADDSTD', ItsGrid.GetValue('grid2', ItsGrid.GetCurrentIndex('grid2'), 'ITEMCD'));

        //ItsGrid.Clear('grid_STD');

        var maria = new ItsMaria('TQC1001_R02', 'LIST_STD');

        maria.AddParam('STDTP', STDTP_FIX);
        maria.AddParam('REVCD', ItsGrid.GetValue('grid3', ItsGrid.GetCurrentIndex('grid3'), 'REVCD'));

        maria.CallProc();

        if (maria.isError) {
            maria.ShowErrMsg();
            return;
        }


        ItsGrid.SetStore('grid_STD', maria.store);

        ItsPop.Open('pop_ADDSTD');

        ItsGrid.Get('grid_STD').autoSizeColumns();
    }
}

// 추가(팝업) "추가" 버튼
ItsButton.Event('btn_ADDSTD').onClick = function () {

    var indx = ItsGrid.Length('grid4');

    for (var i = 0; i < ItsGrid.Length('grid_STD'); i++) {
        if (ItsGrid.IsChecked('grid_STD', i)) {
            var data = ItsGrid.GetRowData('grid_STD', i);
            var newSTDINPUTTP = data['STDCHKTP'] == '02' ? '01' : '02';   // 2026-12-17 점검구분 기본값: 검사방법 측정 = 숫자, 그 밖 = OK/NG (화면에서 바꿀 수 있음)

            ItsGrid.AddRow('grid4', indx, data);

            ItsGrid.SetValue('grid4', indx, 'SAMPLESIZE', 1);
            ItsGrid.SetValue('grid4', indx, 'STDINPUTTP', newSTDINPUTTP);

            if (newSTDINPUTTP != '01') {   // 2026-12-07 OK/NG 판정이라 기준값·공차 0 (2026-12-17 점검구분 기준)
                ItsGrid.SetValue('grid4', indx, 'STDVAL', 0);
                ItsGrid.SetValue('grid4', indx, 'STDMINUS', 0);
                ItsGrid.SetValue('grid4', indx, 'STDPLUS', 0);
            }
            
            var sortNo = 1;
            if (indx - 1 >= 0) {
                sortNo = ItsGrid.GetValue('grid4', indx - 1, 'SORTNO') + 1;
            }
            ItsGrid.SetValue('grid4', indx, 'SORTNO', sortNo);
            indx = ItsGrid.Length('grid4');
        }
    }

    _judgeRefreshAll();
    ItsPop.Close('pop_ADDSTD');

}

// "저장" 버튼
ItsButton.Event('btn_SAVE_DETAIL').onClick = function () {

    // 2026-11-27 검사항목 + 세부항목 + 세부공정 중복 검사: 중복된 줄을 모두 모아 행 번호와 값을 같이 보여줌
    var comboRows = {};   // 조합 → 행 번호(0부터) 목록
    var comboOrder = [];
    var prcdetailMap = ItsGrid.Get('grid4').columns[ItsGrid.$colIndex('grid4', 'PRCDETAIL')].dataMap;

    for (var i = 0; i < ItsGrid.Length('grid4'); i++) {
        var stdcd = (ItsGrid.GetValue('grid4', i, 'STDCD') || '').trim();
        var stdpart = (ItsGrid.GetValue('grid4', i, 'STDPART') || '').trim();
        var prcdetail = (ItsGrid.GetValue('grid4', i, 'PRCDETAIL') || '').trim();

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
        var dupPart = (ItsGrid.GetValue('grid4', r, 'STDPART') || '').trim();
        var dupPrc = (ItsGrid.GetValue('grid4', r, 'PRCDETAIL') || '').trim();
        var dupPrcNm = (dupPrc !== '' && prcdetailMap) ? (prcdetailMap.getDisplayValue(dupPrc) || dupPrc) : dupPrc;

        dupLines.push(' · ' + rows.map(function (n) { return (n + 1) + '행'; }).join(', ') + ' : '
            + (ItsGrid.GetValue('grid4', r, 'STDNM') || '') + ' / '
            + (dupPart === '' ? '(세부항목 없음)' : dupPart) + ' / '
            + (dupPrc === '' ? '(세부공정 없음)' : dupPrcNm));
    }

    if (dupLines.length > 0) {
        ItsGrid.SelectRow('grid4', firstDupRow);
        ItsMsg.Alert('검사항목 + 세부항목 + 세부공정 조합이 중복되었습니다.\n\n' + dupLines.join('\n'));
        return;
    }

    ItsMsg.Confirm("저장하시겠습니까?", function () {
        // 디테일정보 저장(검사항목 리스트)
        var maria2 = new ItsMaria('TQC1001_R02', 'UPDATE_MSTRPTREV_DETAIL');

        maria2.AddParam('REVCD', ItsGrid.GetValue('grid3', ItsGrid.GetCurrentIndex('grid3'), 'REVCD'));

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
                if ((ItsGrid.GetValue('grid4', i, 'STDINPUTTP') || '') == '') {   // 2026-12-17 점검구분 필수
                    ItsGrid.SelectRow('grid4', i);
                    ItsMsg.Alert((i + 1) + '행 점검구분(숫자 / OK/NG)을 선택하세요.\n - 검사항목 : ' + ItsGrid.GetValue('grid4', i, 'STDNM'));
                    return;
                }
                // 2026-12-01 측정 항목은 판정기준 글자를 다시 해석해 기준값·범위·오차·단위를 맞춘 뒤 저장 (해석 안 되면 막음)
                if (ItsGrid.GetValue('grid4', i, 'STDINPUTTP') === '01') {   // 2026-12-17 점검구분 숫자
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

                maria2.AddList('STDCD_LIST', ItsGrid.GetValue('grid4', i, 'STDCD'));
                maria2.AddList('STDNM_LIST', ItsGrid.GetValue('grid4', i, 'STDNM'));
                maria2.AddList('STDPART_LIST', ItsGrid.GetValue('grid4', i, 'STDPART'));   // 세부항목 저장
                maria2.AddList('PRCDETAIL_LIST', ItsGrid.GetValue('grid4', i, 'PRCDETAIL'));   // 세부항목 저장
                maria2.AddList('FEATURE_LIST', ItsGrid.GetValue('grid4', i, 'FEATURE'));   // 세부항목 저장
                maria2.AddList('STDCHKTP_LIST', ItsGrid.GetValue('grid4', i, 'STDCHKTP'));
                maria2.AddList('STDINPUTTP_LIST', ItsGrid.GetValue('grid4', i, 'STDINPUTTP') || '');   // 2026-12-17 점검구분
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
                maria2.AddList('LRYN_LIST', ItsGrid.GetValue('grid4', i, 'LRYN', false) == 'Y' ? 'Y' : 'N');   // 2026-11-26 L/R 유무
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
        var maria = new ItsMaria('TQC1001_R02', 'DELETE_MSTRPTREV_DETAIL');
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

        var maria = new ItsMaria('TQC1001_R02', 'LIST_MSTITEM_COPY');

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
    var maria = new ItsMaria('TQC1001_R02 ', 'LIST_RPTREV');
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
    var maria = new ItsMaria('TQC1001_R02 ', 'LIST_MSTRPTREV_DETAIL');
    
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
            data.REVCD = '';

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
    if (field != 'STDJUDGE' && field != 'STDINPUTTP') return;   // 2026-12-17 검사방법 대신 점검구분이 바뀌면 다시 해석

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
    ItsText.SetValue('txt_STDTP_DRAW', '자주검사');   // 2026-12-17 자주검사 고정 (검사구분 그리드 뺌)
    ItsText.SetValue('txt_ITEM_DRAW', (ItsGrid.GetValue('grid2', i2, 'ITEMCD') || '') + ' / ' + (ItsGrid.GetValue('grid2', i2, 'ITEMNM') || ''));
    ItsText.SetValue('txt_REVNUM_DRAW', ItsGrid.GetValue('grid3', rowIndex, 'REVNUM'));
    ItsFileManager.Clear('file_DRAW');
    if (!_loadDraw()) return;
    ItsPop.Open('pop_DRAW');
}

// 도면 조회 → 미리보기, 리비전 그리드 도면파일명 갱신
function _loadDraw() {
    var maria = new ItsMaria('TQC1001_R02', 'LIST_DRAW');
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
    var maria = new ItsMaria('TQC1001_R02', 'SAVE_DRAW');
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
        var maria = new ItsMaria('TQC1001_R02', 'DEL_DRAW');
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
// 새롭게 추가된 사항 (기준서 프린트)
ItsGrid.Event('grid3').onButtonClick = function (rowIndex, field) {
    if (field == 'POP_DRAW') {   // 2026-12-03 도면 이미지
        _openDraw(rowIndex);
        return;
    }

    if (field == 'PRINT') {
         //수입검사, 초중종검사를 따로 구분 할수 있도록
        var STDTP = STDTP_FIX;

        if (STDTP == 'INTEST') {
            var rpt = new ItsXtraRpt('TQC1001_R02INTEST');
            rpt.AddParam('ITEMID', null);
            if (rpt.isError) {
                ItsMsg.Alert(rpt.errMessage);
                return;
            }

            rpt.Call();
        }
        else if (STDTP == 'PRCTEST') {
            var revcd = ItsGrid.GetValue('grid3', rowIndex, 'REVCD');
            var itemcd = ItsGrid.GetValue('grid2', ItsGrid.GetCurrentIndex('grid2'), 'ITEMID');

            var rpt = new ItsXtraRpt('TQC1001_R02PRCTESTA');
            rpt.AddParam('REVCD', revcd);
            rpt.AddParam('ITEMID', itemcd);
           
            if (rpt.isError) {
                ItsMsg.Alert(rpt.errMessage);
                return;
            }

            rpt.Call();
        
        }
   
    }
};

///*********************************************************************************************************************************************************************************/
// 2026-11-26 엑셀로 검사항목 리스트 올리기
//   양식은 "엑셀 양식" 버튼으로 받는다 (첫 시트 = 입력, 둘째 시트 = 콤보 입력값 안내).
//   검사항목은 검사항목 마스터(MSTSTD) 이름과 같아야 하고, 비워 둔 칸은 마스터 값을 쓴다 (추가(팝업)으로 넣을 때와 같다).
//   엑셀에서 읽은 줄은 grid4 에 추가만 하고, 확인한 뒤 기존 "저장" 버튼으로 저장한다.
//   2026-12-01 기준값·범위·오차 열을 빼고 판정기준 글자만 적는다 (측정 항목은 화면 입력과 같이 JUDGE_PARSE 로 해석)
//   2026-12-17 점검구분(숫자 / OK/NG) 열 추가. 비우면 검사방법 측정 = 숫자, 그 밖 = OK/NG
var XLS_HEAD = ['검사항목', '세부항목', '세부공정', '특성', '검사방법', '점검구분', '측정기기', '측정부위', '검사주기', '단위', '판정기준', '시료수', '정렬순서', '비고'];
var XLS_FIELD = ['STDNM', 'STDPART', 'PRCDETAIL', 'FEATURE', 'STDCHKTP', 'STDINPUTTP', 'STDMACHINE', 'STDPOINT', 'STDCYCLE', 'STDUNIT', 'STDJUDGE', 'SAMPLESIZE', 'SORTNO', 'REMARK'];
var XLS_COMBO = ['PRCDETAIL', 'STDCHKTP', 'STDINPUTTP', 'STDMACHINE', 'STDPOINT', 'STDCYCLE', 'STDUNIT'];   // 이름 또는 코드로 적을 수 있는 칸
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

    var guide = [XLS_HEAD.slice(), ['외경', '', '', '', '측정', '숫자', '', '', '', '', '82 ±0.05', 1, 1, '']];
    XLSX.utils.book_append_sheet(wb, XLSX.utils.aoa_to_sheet(guide), '입력');

    var info = [['칸', '입력할 수 있는 값 (이름 또는 코드)']];
    info.push(['검사항목', '검사항목 마스터에 등록된 이름과 똑같이 적는다. (필수)']);
    info.push(['비워 둔 칸', '검사항목 마스터 값을 쓴다. 시료수는 1, 정렬순서는 맨 뒤 순번.']);
    info.push(['점검구분', '숫자 = 검사값을 숫자로 입력, OK/NG = OK/NG 로 입력. 비우면 검사방법 측정은 숫자, 그 밖은 OK/NG.']);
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

    // 검사항목 마스터 (추가(팝업)과 같은 프로시저)
    var STDTP = STDTP_FIX;
    var maria = new ItsMaria('TQC1001_R02', 'LIST_STD');
    maria.AddParam('STDTP', STDTP);
    maria.AddParam('REVCD', ItsGrid.GetValue('grid3', ItsGrid.GetCurrentIndex('grid3'), 'REVCD'));
    maria.CallProc();
    if (maria.isError) {
        maria.ShowErrMsg();
        return;
    }
    var master = {};
    for (var m = 0; m < maria.store.Length(); m++) {
        var md = maria.store.data[m];
        master[_xlsText(md.STDNM)] = md;
    }

    var opts = {};
    XLS_COMBO.forEach(function (f) { opts[f] = _xlsOptions(f); });

    // 이미 있는 줄과 중복 검사용 (저장 시 검사항목+세부항목+세부공정 중복 불가)
    var used = {};
    for (var g = 0; g < ItsGrid.Length('grid4'); g++) {
        used[(ItsGrid.GetValue('grid4', g, 'STDCD') || '') + '|' + (ItsGrid.GetValue('grid4', g, 'STDPART') || '') + '|' + (ItsGrid.GetValue('grid4', g, 'PRCDETAIL') || '')] = true;
    }

    var errors = [], newRows = [];
    for (var r = hr + 1; r < aoa.length; r++) {
        var line = aoa[r];
        var cell = function (f) { return col[f] === undefined ? '' : _xlsText(line[col[f]]); };
        if (cell('STDNM') == '') {
            var any = false;
            for (var k = 0; k < line.length; k++) { if (_xlsText(line[k]) != '') any = true; }
            if (any) errors.push((r + 1) + '행: 검사항목이 비어 있습니다.');
            continue;
        }

        var std = master[cell('STDNM')];
        if (std == undefined) { errors.push((r + 1) + '행: 검사항목 마스터에 없는 이름입니다. (' + cell('STDNM') + ')'); continue; }

        // 비워 둔 칸은 마스터 값
        var data = {
            STDCD: std.STDCD, STDNM: std.STDNM, STDPART: cell('STDPART'), FEATURE: cell('FEATURE'), PRCDETAIL: '',
            STDCHKTP: std.STDCHKTP, STDINPUTTP: '', STDMACHINE: std.STDMACHINE, STDPOINT: std.STDPOINT, STDCYCLE: std.STDCYCLE,
            STDUNIT: std.STDUNIT, STDRANGE: std.STDRANGE, STDJUDGE: std.STDJUDGE, REMARK: std.REMARK,
            STDVAL: '', STDMINUS: '', STDPLUS: '', SAMPLESIZE: '', SORTNO: ''
        };
        var bad = false;

        XLS_COMBO.forEach(function (f) {
            var v = cell(f);
            if (v == '') return;
            var hit = null;
            opts[f].forEach(function (o) { if (o.name == v || o.code == v) hit = o; });
            if (hit == null && opts[f].length > 0) {
                errors.push((r + 1) + '행: ' + XLS_HEAD[XLS_FIELD.indexOf(f)] + " '" + v + "' 은(는) 없는 값입니다. (양식의 '입력값 안내' 시트 참고)");
                bad = true;
            } else {
                data[f] = hit == null ? v : hit.code;
            }
        });

        XLS_NUM.forEach(function (f) {
            var v = cell(f);
            if (v == '') return;
            var n = Number(v.replace(/,/g, ''));
            if (isNaN(n)) {
                errors.push((r + 1) + '행: ' + XLS_HEAD[XLS_FIELD.indexOf(f)] + " '" + v + "' 은(는) 숫자가 아닙니다.");
                bad = true;
            } else {
                data[f] = n;
            }
        });
        if (cell('STDJUDGE') != '') data.STDJUDGE = cell('STDJUDGE');
        if (cell('REMARK') != '') data.REMARK = cell('REMARK');
        if (bad) continue;

        // 저장 화면 검사와 같은 규칙
        if (data.SAMPLESIZE === '') data.SAMPLESIZE = 1;
        if (data.SAMPLESIZE < 1 || data.SAMPLESIZE > 10 || data.SAMPLESIZE !== Math.floor(data.SAMPLESIZE)) {
            errors.push((r + 1) + '행: 시료수는 1~10 사이의 정수여야 합니다.');
            continue;
        }
        if (data.STDINPUTTP == '') data.STDINPUTTP = data.STDCHKTP == '02' ? '01' : '02';   // 2026-12-17 점검구분 비우면 검사방법으로
        // 2026-12-01 측정 항목은 판정기준 글자를 해석해 기준값·범위·오차·단위를 채움 (화면 입력과 같은 규칙, 2026-12-17 점검구분 숫자 기준)
        if (data.STDINPUTTP == '01') {
            var jr = JUDGE_PARSE(data.STDJUDGE);
            if (jr.ERROR != '' && _allowNoParse(data.STDJUDGE)) {
                // 2026-12-16 자주검사는 해석 불가 기준도 올림 (범위 빈값 = 현장에서 직접 판정)
                data.STDRANGE = ''; data.STDVAL = 0; data.STDMINUS = 0; data.STDPLUS = 0;
            } else if (jr.ERROR != '') {
                errors.push((r + 1) + '행: 판정기준 ' + (data.STDJUDGE ? "'" + data.STDJUDGE + "' " : '') + '- ' + jr.ERROR.split('\n')[0]);
                continue;
            } else {
                data.STDRANGE = jr.STDRANGE; data.STDVAL = jr.STDVAL; data.STDMINUS = jr.STDMINUS; data.STDPLUS = jr.STDPLUS;
                if (jr.STDUNIT != '') data.STDUNIT = jr.STDUNIT;
            }
        } else {
            data.STDVAL = 0; data.STDMINUS = 0; data.STDPLUS = 0;
        }

        var key = data.STDCD + '|' + data.STDPART + '|' + data.PRCDETAIL;
        if (used[key]) { errors.push((r + 1) + '행: 검사항목 + 세부항목 + 세부공정이 이미 있거나 엑셀에서 중복됩니다. (' + data.STDNM + ')'); continue; }
        used[key] = true;

        newRows.push(data);
    }

    if (errors.length > 0) {
        ItsMsg.Alert('엑셀에 고칠 곳이 ' + errors.length + '건 있어 한 줄도 올리지 않았습니다.\n\n' + errors.slice(0, 15).join('\n') + (errors.length > 15 ? '\n... 외 ' + (errors.length - 15) + '건' : ''));
        return;
    }
    if (newRows.length == 0) {
        ItsMsg.Alert('올릴 줄이 없습니다.');
        return;
    }

    var indx = ItsGrid.Length('grid4');
    var sortNo = indx > 0 ? (Number(ItsGrid.GetValue('grid4', indx - 1, 'SORTNO')) || 0) : 0;
    for (var n = 0; n < newRows.length; n++) {
        if (newRows[n].SORTNO === '') newRows[n].SORTNO = ++sortNo; else sortNo = Math.max(sortNo, newRows[n].SORTNO);
        newRows[n].isRowCheck = true;   // 2026-12-17 체크된 채로 넣음 (저장은 체크한 줄만 보내서, 꺼진 채면 저장을 눌러도 아무것도 저장되지 않았음)
        ItsGrid.AddRow('grid4', indx, newRows[n]);
        indx = ItsGrid.Length('grid4');
    }

    _judgeRefreshAll();
    ItsMsg.Alert(newRows.length + '줄을 검사항목 리스트에 추가했습니다.\n내용을 확인한 뒤 "저장" 버튼을 눌러야 저장됩니다.');
}
