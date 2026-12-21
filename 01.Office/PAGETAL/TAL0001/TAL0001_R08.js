/// <reference path="../../Script/reference.js" />

// 월별 현황 조회 데이터 및 선택 상태
var CYCLE_DATA = [];
var SEL_MONTH = '';
var SEL_EQMCD = '';

// 점검값 입력 팝업 대상 그리드 및 행 인덱스
var KEYPAD_GRID = 'grid3';
var KEYPAD_ROW = -1;

/* 페이지 로드 시 수행 */
ItsPage.Load = function () {
    // 점검이력 그리드 생성 (우클릭 메뉴 비활성화)
    ItsGrid.Create('grid1', { isCheckBoxGrid: false, isSubTotalGrid: false, contextMenu: false }, [
        column.create('점검일자', 'BASEDATE', { width: 110, align: 'center' }),
        column.create('점검유형', 'CHKTP', { width: 90, align: 'center', columnType: enumColumnTypes.combo, gpcd: 'CHKTP' }),
        column.create('점검자', 'EMPNM', { width: 90, align: 'center' }),
        column.create('점검상태', 'STATUS', { width: 90, align: 'center' }),
        column.create('문제점', 'PROBLEM', { width: 150 }),
        column.create('조치사항', 'SOLUTION', { width: 150 }),
        column.create('점검월', 'YYYYMM', { hidden: true }),
        column.create('점검자코드', 'EMPCD', { hidden: true }),
        column.create('점검키', 'CHKRSTKEY', { hidden: true }),
    ]);

    ItsGrid.Create('grid2', { isCheckBoxGrid: false, isSubTotalGrid: false, contextMenu: false }, CREATE_ITEM_COLUMNS(false));
    ItsGrid.Create('grid3', { isCheckBoxGrid: false, isSubTotalGrid: false, contextMenu: false }, CREATE_ITEM_COLUMNS(true));
    ItsGrid.Create('grid4', { isCheckBoxGrid: false, isSubTotalGrid: false, contextMenu: false }, CREATE_ITEM_COLUMNS(true));
    BIND_ITEM_INPUT_CLICK('grid3');
    BIND_ITEM_INPUT_CLICK('grid4');

    SEL_MONTH = ('0' + (new Date().getMonth() + 1)).slice(-2);

    // 조회년도 기본값 선택
    ItsCombo.SetValueByIndex('cmb_SYEAR', 4);
};

// 점검항목 그리드 컬럼 생성
function CREATE_ITEM_COLUMNS(isEdit) {
    return [
        column.create('적용 REV', 'REVNM', { width: 90, align: 'center' }),
        column.create('계획구분', 'PLANTP', { hidden: true }),
        column.create('점검코드', 'CHKKNDCD', { hidden: true }),
        column.create('점검항목', 'CHKKNDNM', { width: 180 }),
        column.create('점검방법', 'CHKMTHDESC', { width: 180 }),
        column.create('판정기준', 'CHKMTH', { width: 100, align: 'center', columnType: enumColumnTypes.combo, gpcd: 'CHKMTH' }),
        column.create('점검값구분', 'CHKVALTP', { width: 100, align: 'center', columnType: enumColumnTypes.combo, gpcd: 'CHKVALTP' }),
        column.create('점검값', 'CHKVALUE', isEdit ? { width: 90, align: 'center', backColor: '#FFFFFF', readOnly: false } : { width: 90, align: 'center' }),   // 2026-12-17 숫자 항목은 칸에 바로 입력
        column.create('특이사항', 'REMARK', { width: 200, readOnly: !isEdit }),
    ];
}

// 그리드 컬럼 너비 자동 맞춤
// 2026-12-07 점검·수정 팝업(grid3·grid4) 특이사항 칸은 값이 없어도 남은 너비만큼 크게 고정 (최소 300px)
function AUTO_SIZE_GRID(gridId) {
    var grid = ItsGrid.Get(gridId);
    grid.autoSizeColumns();

    if (gridId == 'grid3' || gridId == 'grid4') {
        var col = grid.getColumn('REMARK');
        col.minWidth = 300;
        col.width = '*';
        col.allowResizing = false;
    }
}

// 버튼 동작 가능 여부 확인
function CHECK_ACTION(action) {
    if (!SEL_EQMCD) {
        ItsMsg.Alert('설비를 먼저 선택하세요.');
        return false;
    }

    var month = parseInt(SEL_MONTH, 10) + '월';
    var status = GET_STATUS(SEL_EQMCD);

    if (action == 'REG') {
        if (status == '점검완료') {
            ItsMsg.Alert(month + ' 정기점검이 이미 등록되어 있습니다. [수정]으로 고쳐주세요.');
            return false;
        }
        return true;
    }

    if (status != '점검완료') {
        ItsMsg.Alert(month + ' 정기점검이 아직 등록되지 않았습니다. [점검]으로 먼저 등록해주세요.');
        return false;
    }
    return true;
}

// 사원명 표시 처리
function SET_FIND_NAME(findId, name) {
    if (name && !ItsFind.GetNameValue(findId)) {
        $('input#' + findId).siblings('.ItsFind_name').val(name);
    }
}

// 선택 년월 반환 (YYYY-MM)
function GET_YYYYMM() {
    return ItsCombo.GetValue('cmb_SYEAR') + '-' + SEL_MONTH;
}

// 선택 설비의 선택 월 점검상태 반환
function GET_STATUS(eqmCd) {
    for (var i = 0; i < CYCLE_DATA.length; i++) {
        if (CYCLE_DATA[i].EQMCD == eqmCd) {
            return CYCLE_DATA[i]['M' + SEL_MONTH];
        }
    }
    return '';
}

// 선택 설비의 선택 월 배정 점검자 반환
function GET_PLAN_EMP(eqmCd) {
    for (var i = 0; i < CYCLE_DATA.length; i++) {
        if (CYCLE_DATA[i].EQMCD == eqmCd) {
            return {
                EMPCD: CYCLE_DATA[i]['M' + SEL_MONTH + 'EMPCD'],
                EMPNM: CYCLE_DATA[i]['M' + SEL_MONTH + 'EMPNM']
            };
        }
    }
    return { EMPCD: '', EMPNM: '' };
}

/* 월별 현황 및 설비 카드 */
// 월별 정기점검 현황 조회
function SEARCH_CYCLE() {
    var maria = new ItsMaria('TAL0001_R08', 'LIST_CYCLE_EQMCD');
    maria.AddParam('SYEAR', ItsCombo.GetValue('cmb_SYEAR'));
    maria.AddParam('EQMCD', ItsFind.GetValue('find_EQMCD'));
    maria.AddParam('EMPCD', ItsFind.GetValue('find_EMPCD'));
    maria.CallProc();
    if (maria.isError) {
        maria.ShowErrMsg();
        return;
    }

    CYCLE_DATA = maria.store.data;
    RENDER_MONTH();
    RENDER_EQM();
}

// 1~12월 탭 렌더링
function RENDER_MONTH() {
    var html = '';
    for (var m = 1; m <= 12; m++) {
        var mm = ('0' + m).slice(-2);
        html += '<button type="button" class="month-btn' + (mm == SEL_MONTH ? ' active' : '') + '" data-month="' + mm + '">' + m + '월</button>';
    }
    $('#MONTH_LIST').html(html);
}

// 선택 월 점검 대상 설비 카드 렌더링
function RENDER_EQM() {
    var html = '';
    var hasSelected = false;

    // 2026-11-24 작업장·공정·라인 콤보 필터
    var lineCd = ItsCombo.GetValue('cmb_LINECD') || '';
    var eqmTp = ItsCombo.GetValue('cmb_EQMTP') || '';
    var eqmGroup1 = ItsCombo.GetValue('cmb_EQMGROUP1') || '';

    CYCLE_DATA.forEach(function (row) {
        var status = row['M' + SEL_MONTH];
        if (status == '') {
            return;
        }
        if ((lineCd != '' && row.LINECD != lineCd) || (eqmTp != '' && row.EQMTP != eqmTp) || (eqmGroup1 != '' && row.EQMGROUP1 != eqmGroup1)) {
            return;
        }
        if (row.EQMCD == SEL_EQMCD) {
            hasSelected = true;
        }
        html += '<button type="button" class="eqm-btn ' + (status == '점검완료' ? 'done' : 'need') + (row.EQMCD == SEL_EQMCD ? ' active' : '') + '"'
            + ' data-eqmcd="' + row.EQMCD + '" title="' + status + '">'
            + '<span class="eqm-cd">' + row.EQMCD + '</span>'
            + '<span class="eqm-nm">' + (row.EQMNM || '') + '</span>'
            + '</button>';
    });

    if (html == '') {
        html = '<span class="eqm-empty">' + parseInt(SEL_MONTH, 10) + '월 정기점검 대상 설비가 없습니다.</span>';
    }
    $('#EQM_LIST').html(html);

    if (!hasSelected) {
        SEL_EQMCD = '';
    }
    LOAD_DETAIL();
}

// 조회년도 변경 이벤트
ItsCombo.Event('cmb_SYEAR').onChanged = function (value, oldValue) {
    SEARCH_CYCLE();
};

// 설비 선택 변경 이벤트
ItsFind.Event('find_EQMCD').onChanged = function (value, oldValue) {
    SEARCH_CYCLE();
};

// 2026-12-07 점검자 선택 변경 이벤트 (EQM1001_R04 와 같이 계획·실적 점검자로 조회)
ItsFind.Event('find_EMPCD').onChanged = function (value, oldValue) {
    SEARCH_CYCLE();
};

// 2026-11-24 작업장 변경 시 공정·라인 콤보를 그 작업장 기준으로 변경 (EQM1001_R04 와 같음), 설비 find·카드 필터
ItsCombo.Event('cmb_LINECD').onChanged = function (value, oldValue) {
    ItsCombo.SetRef01('cmb_EQMTP', ItsCombo.GetValue('cmb_LINECD'));
    ItsCombo.SetValue('cmb_EQMTP', '', false);

    ItsCombo.SetRef01('cmb_EQMGROUP1', ItsCombo.GetValue('cmb_LINECD'), false);
    ItsCombo.SetRef02('cmb_EQMGROUP1', '');
    ItsCombo.SetValue('cmb_EQMGROUP1', '', false);

    APPLY_EQM_FILTER();
};

// 2026-11-24 공정 변경 시 라인 콤보를 그 공정 기준으로 변경, 설비 find·카드 필터
ItsCombo.Event('cmb_EQMTP').onChanged = function (value, oldValue) {
    ItsCombo.SetRef02('cmb_EQMGROUP1', ItsCombo.GetValue('cmb_EQMTP'));
    ItsCombo.SetValue('cmb_EQMGROUP1', '', false);

    APPLY_EQM_FILTER();
};

// 2026-11-24 라인 변경 시 설비 find·카드 필터
ItsCombo.Event('cmb_EQMGROUP1').onChanged = function (value, oldValue) {
    APPLY_EQM_FILTER();
};

// 2026-11-24 설비 find 목록을 작업장(REF05)·공정(REF01)·라인(REF02)으로 거르고, 선택 설비는 비우고, 설비 카드를 다시 그림
// ItsFind.SetRef0N 은 매번 change 이벤트를 일으켜 find onChanged(월별 현황 조회)가 여러 번 불리므로 REF 속성만 바꾼다
function APPLY_EQM_FILTER() {
    var $find = $('input#find_EQMCD');
    $find.attr('data-ref01', ItsCombo.GetValue('cmb_EQMTP') || '');
    $find.attr('data-ref02', ItsCombo.GetValue('cmb_EQMGROUP1') || '');
    $find.attr('data-ref05', ItsCombo.GetValue('cmb_LINECD') || '');

    if (ItsFind.GetValue('find_EQMCD')) {
        ItsFind.SetValue('find_EQMCD', '');   // onChanged 에서 다시 조회
    } else {
        RENDER_EQM();
    }
}

// 월 탭 클릭 이벤트
$(document).on('click', '#MONTH_LIST .month-btn', function () {
    SEL_MONTH = $(this).attr('data-month');
    $('#MONTH_LIST .month-btn').removeClass('active');
    $(this).addClass('active');
    RENDER_EQM();
});

// 설비 카드 클릭 이벤트
$(document).on('click', '#EQM_LIST .eqm-btn', function () {
    SEL_EQMCD = $(this).attr('data-eqmcd');
    $('#EQM_LIST .eqm-btn').removeClass('active');
    $(this).addClass('active');
    LOAD_DETAIL();
});

// 조회 버튼 클릭 이벤트
ItsButton.Event('btn_SEARCH').onClick = function () {
    SEARCH_CYCLE();
};

/* 선택 설비 상세 정보 조회 */
// 선택 설비의 점검 실적 또는 계획 상세 조회
function LOAD_DETAIL() {
    ItsGrid.Clear('grid1');
    ItsGrid.Clear('grid2');

    var status = GET_STATUS(SEL_EQMCD);
    if (status == '') {
        return;
    }

    var yyyymm = GET_YYYYMM();
    var maria;
    if (status == '점검완료') {
        maria = new ItsMaria('TAL0001_R08', 'SEARCH_CHKRSTEQM');
        maria.AddParam('EQMCD', SEL_EQMCD);
        maria.AddParam('YYYYMM', yyyymm);
        maria.CallProc();
        if (maria.isError) {
            maria.ShowErrMsg();
            return;
        }
        var rst = maria.store.data[0];
        ItsGrid.SetStore('grid1', {
            data: [{
                YYYYMM: yyyymm, CHKTP: '02', STATUS: status, BASEDATE: rst.BASEDATE, EMPCD: rst.EMPCD, EMPNM: rst.EMPNM || rst.EMPCD,
                CHKRSTKEY: rst.CHKRSTKEY, PROBLEM: rst.PROBLEM || '', SOLUTION: rst.SOLUTION || '', BACKGROUND: '#E3F6E3'
            }]
        });
        ItsGrid.SetStore('grid2', maria.storeExtend1);
    } else {
        maria = new ItsMaria('TAL0001_R08', 'LIST_PLAN_EQM02');
        maria.AddParam('EQMCD', SEL_EQMCD);
        maria.AddParam('YYYYMM', yyyymm);
        maria.CallProc();
        // 배정 점검자 정보 바인딩
        var planEmp = GET_PLAN_EMP(SEL_EQMCD);
        ItsGrid.SetStore('grid1', {
            data: [{
                YYYYMM: yyyymm, CHKTP: '02', STATUS: status,
                EMPCD: planEmp.EMPCD, EMPNM: planEmp.EMPNM || planEmp.EMPCD, BACKGROUND: '#FFE1E1'
            }]
        });
        if (!maria.isError) {
            ItsGrid.SetStore('grid2', maria.store);
        }
    }
    AUTO_SIZE_GRID('grid1');
    AUTO_SIZE_GRID('grid2');
}

/* 점검 등록 */
// 점검 등록 팝업 오픈
ItsButton.Event('btn_REG').onClick = function () {
    if (!CHECK_ACTION('REG')) {
        return;
    }
    var yyyymm = GET_YYYYMM();
    var maria = new ItsMaria('TAL0001_R08', 'LIST_PLAN_EQM02');
    maria.AddParam('EQMCD', SEL_EQMCD);
    maria.AddParam('YYYYMM', yyyymm);
    maria.CallProc();
    if (maria.isError) {
        maria.ShowErrMsg();
        return;
    }

    var plan = maria.store.data[0];

    // 2026-12-07 점검일자는 계획년월과 관계없이 오늘로 시작 (EQM1001_R04 와 같음, 다른 달 날짜로도 등록 가능)
    ItsPage.InitData('pdiv1');
    ItsFind.SetValue('pop1_find_EQMCD', SEL_EQMCD);
    ItsDate.SetValue('pop1_date_BASEDATE', ItsHelper.GetYearMonthDay());
    ItsText.SetValue('pop1_txt_YYYYMM', yyyymm);
    ItsText.SetValue('pop1_txt_REVCD', plan.EQMREVCD);
    ItsText.SetValue('pop1_txt_GRPREVCD', plan.GRPREVCD);
    if (plan.PLANEMPCD) {
        ItsFind.SetValue('pop1_find_EMPCD', plan.PLANEMPCD);
        SET_FIND_NAME('pop1_find_EMPCD', plan.PLANEMPNAME);
    } else if (plan.PLANEMPNM) {
        ItsMsg.Toast('주기관리 점검자(' + plan.PLANEMPNM + ')를 사원 목록에서 찾지 못했습니다. 점검자를 직접 선택해주세요.');
    }

    // 새 점검: OK/NG 항목(점검값구분 03)은 OK 를 미리 넣음
    maria.store.data.forEach(function (row) {
        if (row.CHKVALTP == '03' && $.trim(String(row.CHKVALUE || '')) == '') row.CHKVALUE = 'OK';
    });

    ItsGrid.SetStore('grid3', maria.store);
    ItsPop.Open('pop1');
    AUTO_SIZE_GRID('grid3');
};

// 점검 등록 저장
ItsPop.Event('pop1').onAddBtnClick = function () {
    ItsGrid.Get('grid3').finishEditing();
    var maria = new ItsMaria('TAL0001_R08', 'ADD_CHKRSTEQM');
    maria.AddPanel('pdiv1');
    for (var i = 0; i < ItsGrid.Length('grid3'); i++) {
        maria.AddList('CHKKNDCD_LIST', ItsGrid.GetValue('grid3', i, 'CHKKNDCD'));
        maria.AddList('PLANTP_LIST', ItsGrid.GetValue('grid3', i, 'PLANTP'));
        maria.AddList('CHKVALUE_LIST', ItsGrid.GetValue('grid3', i, 'CHKVALUE'));
        maria.AddList('REMARK_LIST', ItsGrid.GetValue('grid3', i, 'REMARK'));
    }
    maria.CallProc();
    if (maria.isError) {
        maria.ShowErrMsg();
        return;
    }

    SEND_APRV_NOTICE(maria.store.GetValue(0, 'CHKRSTKEY'));

    ItsPop.Close('pop1');
    ItsMsg.Toast(ItsMsg.CommonMsg.SaveComplete());
    SEARCH_CYCLE();
};

// 2026-12-14 설비 담당자에게 두레이 승인 요청 알림 (EQM1001_R04 와 같음, 실패해도 등록은 유지)
function SEND_APRV_NOTICE(chkrstkey) {
    $.ajax({
        async: true,
        url: '../../Controller/DoorayNotice.aspx',
        type: 'post',
        dataType: 'text',
        data: { CHKRSTKEY: chkrstkey },
        success: function (data) {
            if (data.substring(0, 6).toUpperCase() == 'ERROR:') {
                console.log(data);
                ItsMsg.Toast('승인 요청 알림을 보내지 못했습니다.');
            }
        },
        error: function (xhr, status, error) {
            console.log(error);
            ItsMsg.Toast('승인 요청 알림을 보내지 못했습니다.');
        }
    });
}

ItsPop.Event('pop1').onCancelBtnClick = function () {
    ItsPop.Close('pop1');
};

/* 점검 수정 및 삭제 */
// 점검 수정 팝업 오픈
ItsButton.Event('btn_EDIT').onClick = function () {
    if (!CHECK_ACTION('EDIT')) {
        return;
    }
    var maria = new ItsMaria('TAL0001_R08', 'SEARCH_CHKRSTEQM');
    maria.AddParam('EQMCD', SEL_EQMCD);
    maria.AddParam('YYYYMM', GET_YYYYMM());
    maria.CallProc();
    if (maria.isError) {
        maria.ShowErrMsg();
        return;
    }

    ItsPage.InitData('pdiv2');
    ItsPage.SetStore('pdiv2', maria.store.data[0]);
    SET_FIND_NAME('pop2_find_EMPCD', maria.store.data[0].EMPNM);
    ItsGrid.SetStore('grid4', maria.storeExtend1);
    ItsPop.Open('pop2');
    AUTO_SIZE_GRID('grid4');
};

// 점검 수정 저장
ItsPop.Event('pop2').onAddBtnClick = function () {
    ItsGrid.Get('grid4').finishEditing();
    var maria = new ItsMaria('TAL0001_R08', 'SAVE_CHKRSTEQM');
    maria.AddPanel('pdiv2');
    for (var i = 0; i < ItsGrid.Length('grid4'); i++) {
        maria.AddList('CHKKNDCD_LIST', ItsGrid.GetValue('grid4', i, 'CHKKNDCD'));
        maria.AddList('PLANTP_LIST', ItsGrid.GetValue('grid4', i, 'PLANTP'));
        maria.AddList('CHKVALUE_LIST', ItsGrid.GetValue('grid4', i, 'CHKVALUE'));
        maria.AddList('REMARK_LIST', ItsGrid.GetValue('grid4', i, 'REMARK'));
    }
    maria.CallProc();
    if (maria.isError) {
        maria.ShowErrMsg();
        return;
    }

    ItsPop.Close('pop2');
    ItsMsg.Toast(ItsMsg.CommonMsg.SaveComplete());
    SEARCH_CYCLE();
};

ItsPop.Event('pop2').onCancelBtnClick = function () {
    ItsPop.Close('pop2');
};

// 점검 실적 삭제
ItsButton.Event('btn_DELETE').onClick = function () {
    if (!CHECK_ACTION('DELETE')) {
        return;
    }
    var CHKRSTKEY = ItsGrid.GetValue('grid1', 0, 'CHKRSTKEY');

    ItsMsg.Confirm('선택한 정기점검 실적을 삭제하시겠습니까?', function () {
        var maria = new ItsMaria('TAL0001_R08', 'DELETE_CHKRSTEQM');
        maria.AddParam('CHKRSTKEY', CHKRSTKEY);
        maria.CallProc();
        if (maria.isError) {
            maria.ShowErrMsg();
            return;
        }

        ItsMsg.Toast(ItsMsg.CommonMsg.DeleteComplete());
        SEARCH_CYCLE();
    });
};

/* 점검값 입력 */
// 점검값 입력 팝업 오픈 (OK/NG 및 숫자패드 분기)
function OPEN_ITEM_INPUT(gridId, rowIndex, field) {
    if (field != 'CHKVALUE') {
        return;
    }
    KEYPAD_GRID = gridId;
    KEYPAD_ROW = rowIndex;

    if (ItsGrid.GetValue(gridId, rowIndex, 'CHKVALTP') == '03') {
        ItsPop.Open('pop_OK');
    } else {
        ItsText.SetValue('txt_VALUE_TAL0001_R08', '');
        ItsPop.Open('pop_NUM');
    }
}

// 점검값 셀 클릭 이벤트 바인딩
// 2026-12-17 숫자 항목: 한 번 누르면 칸에 바로 입력(커서, 키보드), 두 번 누르면 숫자 키패드
//            OK/NG 항목(점검값구분 03): 지금처럼 한 번 누르면 OK/NG 팝업 (칸 편집은 막음)
function BIND_ITEM_INPUT_CLICK(gridId) {
    var grid = ItsGrid.Get(gridId);
    var isNum = function (row) { return ItsGrid.GetValue(gridId, row, 'CHKVALTP') != '03'; };

    grid.hostElement.addEventListener('click', function (e) {
        var ht = grid.hitTest(e);
        if (ht.cellType != wijmo.grid.CellType.Cell) {
            return;
        }
        var field = grid.columns[ht.col].binding;
        if (field == 'CHKVALUE' && isNum(ht.row)) {
            if (grid.activeEditor) return;
            grid.select(ht.row, ht.col);
            grid.startEditing(true, ht.row, ht.col);   // 태블릿 키보드가 뜨도록 칸을 입력 상태로
            return;
        }
        OPEN_ITEM_INPUT(gridId, ht.row, field);
    });

    grid.hostElement.addEventListener('dblclick', function (e) {
        var ht = grid.hitTest(e);
        if (ht.cellType != wijmo.grid.CellType.Cell || grid.columns[ht.col].binding != 'CHKVALUE' || !isNum(ht.row)) return;
        grid.finishEditing(false);   // 칸에 치던 값 먼저 확정
        OPEN_ITEM_INPUT(gridId, ht.row, 'CHKVALUE');
    });

    grid.beginningEdit.addHandler(function (s, e) {
        if (s.columns[e.col].binding == 'CHKVALUE' && !isNum(e.row)) e.cancel = true;
    });

    // 칸에 친 값은 숫자만 (아니면 비움)
    grid.cellEditEnded.addHandler(function (s, e) {
        if (s.columns[e.col].binding != 'CHKVALUE') return;
        var raw = ItsGrid.GetValue(gridId, e.row, 'CHKVALUE');
        var v = $.trim(raw == null ? '' : String(raw));
        if (v != '' && !/^-?(\d+\.?\d*|\.\d+)$/.test(v)) {
            ItsMsg.Alert('점검값은 숫자만 입력하세요.');
            v = '';
        }
        ItsGrid.SetValue(gridId, e.row, 'CHKVALUE', v == '' ? '' : Number(v));
    });
}

// 숫자패드 입력 처리
function KEYPAD_APPEND(ch) {
    var value = ItsText.GetValue('txt_VALUE_TAL0001_R08');
    if (ch == '.') {
        if (value.indexOf('.') >= 0) {
            return;
        }
        value = value == '' ? '0.' : value + '.';
    } else if (value == '0') {
        value = ch;     // 2026-12-10 빈 칸에서도 0 입력 가능, "0" 뒤 숫자는 "05" 가 아니라 "5"
    } else {
        value += ch;
    }
    ItsNum.SetValue('txt_VALUE_TAL0001_R08', value);
}

ItsButton.Event('btn_1_TAL0001_R08').onClick = function () { KEYPAD_APPEND('1'); };
ItsButton.Event('btn_2_TAL0001_R08').onClick = function () { KEYPAD_APPEND('2'); };
ItsButton.Event('btn_3_TAL0001_R08').onClick = function () { KEYPAD_APPEND('3'); };
ItsButton.Event('btn_4_TAL0001_R08').onClick = function () { KEYPAD_APPEND('4'); };
ItsButton.Event('btn_5_TAL0001_R08').onClick = function () { KEYPAD_APPEND('5'); };
ItsButton.Event('btn_6_TAL0001_R08').onClick = function () { KEYPAD_APPEND('6'); };
ItsButton.Event('btn_7_TAL0001_R08').onClick = function () { KEYPAD_APPEND('7'); };
ItsButton.Event('btn_8_TAL0001_R08').onClick = function () { KEYPAD_APPEND('8'); };
ItsButton.Event('btn_9_TAL0001_R08').onClick = function () { KEYPAD_APPEND('9'); };
ItsButton.Event('btn_0_TAL0001_R08').onClick = function () { KEYPAD_APPEND('0'); };
ItsButton.Event('btn_DOT_TAL0001_R08').onClick = function () { KEYPAD_APPEND('.'); };

ItsButton.Event('btn_DEL_TAL0001_R08').onClick = function () {
    var value = ItsText.GetValue('txt_VALUE_TAL0001_R08');
    ItsNum.SetValue('txt_VALUE_TAL0001_R08', value.substring(0, value.length - 1));
};

ItsButton.Event('btn_CLEAR_TAL0001_R08').onClick = function () {
    ItsText.SetValue('txt_VALUE_TAL0001_R08', '');
};

// 숫자 점검값 적용
ItsButton.Event('btn_ADDVAL_TAL0001_R08').onClick = function () {
    var value = ItsText.GetValue('txt_VALUE_TAL0001_R08').replace(/\.$/, '');
    ItsGrid.SetValue(KEYPAD_GRID, KEYPAD_ROW, 'CHKVALUE', value == '' ? '' : Number(value));
    ItsPop.Close('pop_NUM');
};

// 판정(OK/NG) 점검값 적용
ItsButton.Event('btn_OK_TAL0001_R08').onClick = function () {
    ItsGrid.SetValue(KEYPAD_GRID, KEYPAD_ROW, 'CHKVALUE', 'OK');
    ItsPop.Close('pop_OK');
};

ItsButton.Event('btn_NG_TAL0001_R08').onClick = function () {
    ItsGrid.SetValue(KEYPAD_GRID, KEYPAD_ROW, 'CHKVALUE', 'NG');
    ItsPop.Close('pop_OK');
};

/* 문제점 및 조치사항 */
// 문제점 및 조치사항 팝업 오픈
ItsButton.Event('btn_REMARK').onClick = function () {
    if (!CHECK_ACTION('REMARK')) {
        return;
    }
    ItsTextArea.SetValue('txtArea_PROBLEM', ItsGrid.GetValue('grid1', 0, 'PROBLEM'));
    ItsTextArea.SetValue('txtArea_SOLUTION', ItsGrid.GetValue('grid1', 0, 'SOLUTION'));
    ItsPop.Open('pop_PROB_SOL');
};

// 문제점 및 조치사항 팝업 위치 및 높이 보정
ItsPop.Event('pop_PROB_SOL').onPopOpened = function () {
    $('#pop_PROB_SOL').css('height', 'auto');
    $('#pop_PROB_SOL').height($('#pop_PROB_SOL').height() + 45);
    $('#pop_PROB_SOL').dialog('option', 'position', { my: 'center', at: 'center', of: window });
};

// 문제점 및 조치사항 저장
ItsPop.Event('pop_PROB_SOL').onAddBtnClick = function () {
    var maria = new ItsMaria('TAL0001_R08', 'SAVE_CHKRSTEQM');
    maria.AddParam('EQMCD', SEL_EQMCD);
    maria.AddParam('YYYYMM', GET_YYYYMM());
    maria.AddParam('CHKRSTKEY', ItsGrid.GetValue('grid1', 0, 'CHKRSTKEY'));
    maria.AddParam('BASEDATE', ItsGrid.GetValue('grid1', 0, 'BASEDATE'));
    maria.AddParam('EMPCD', ItsGrid.GetValue('grid1', 0, 'EMPCD'));
    maria.AddParam('PROBLEM', ItsTextArea.GetValue('txtArea_PROBLEM'));
    maria.AddParam('SOLUTION', ItsTextArea.GetValue('txtArea_SOLUTION'));
    for (var i = 0; i < ItsGrid.Length('grid2'); i++) {
        maria.AddList('CHKKNDCD_LIST', ItsGrid.GetValue('grid2', i, 'CHKKNDCD'));
        maria.AddList('PLANTP_LIST', ItsGrid.GetValue('grid2', i, 'PLANTP'));
        maria.AddList('CHKVALUE_LIST', ItsGrid.GetValue('grid2', i, 'CHKVALUE'));
        maria.AddList('REMARK_LIST', ItsGrid.GetValue('grid2', i, 'REMARK'));
    }
    maria.CallProc();
    if (maria.isError) {
        maria.ShowErrMsg();
        return;
    }

    ItsPop.Close('pop_PROB_SOL');
    ItsMsg.Toast(ItsMsg.CommonMsg.SaveComplete());
    SEARCH_CYCLE();
};

ItsPop.Event('pop_PROB_SOL').onCancelBtnClick = function () {
    ItsPop.Close('pop_PROB_SOL');
};
