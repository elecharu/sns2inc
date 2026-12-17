/// <reference path="../../Script/reference.js" />

// 점검값 입력 팝업(pop_NUM / pop_OK)을 등록(grid3)·수정(grid4)이 같이 쓰므로, 값을 넣을 그리드를 기억한다
var KEYPAD_GRID = 'grid3';

// 2026-12-14 같은 점검코드를 판정범위만 달리해 여러 줄 (순번 CHKSEQ): 등록·수정 때 점검코드 + 순번을 보냄
// 2026-12-16 점검기준 해석 불가 숫자 항목은 판정 칸을 눌러 합격/불합격을 직접 고름. 자동판정·직접 판정 모두 저장 (JUDGE_LIST)

/* 페이지 접근 시 수행 */
ItsPage.Load = function () {
    ItsGrid.Create('grid1', { isCheckBoxGrid: false, isSubTotalGrid: true }, [
        column.create('점검시간', 'CHKTIME', { width: 150, align: 'center' }),
        column.create('점검자', 'EMPCD', { width: 110, align: 'center', columnType: enumColumnTypes.combo, gpcd: 'EMPCD' }),
        column.create('점검키', 'CHKRSTKEY', { width: 150, align: 'center', hidden: true }),
    ]);

    ItsGrid.Create('grid2', { isCheckBoxGrid: false, isSubTotalGrid: true }, [
        column.create('점검명', 'CHKKNDNM', { width: 150, align: 'center' }),
        column.create('점검항목', 'CHKLOC', { width: 110, align: 'center', columnType: enumColumnTypes.combo, gpcd: 'CHKLOC' }),
        column.create('점검방법', 'CHKMTH', { width: 110, align: 'center', columnType: enumColumnTypes.combo, gpcd: 'CHKMTH' }),
        column.create('점검값', 'CHKVALUE', { width: 110, align: 'center' }),
        column.create('판정', 'JUDGE', { width: 80, align: 'center' }),                  // 2026-11-26 자동판정 (화면 표시만)
        column.create('점검기준', 'CHKSTD', { width: 130, align: 'center' }),            // 2026-11-26
        column.create('점검주기', 'CHKCYCLE', { width: 110, align: 'center', columnType: enumColumnTypes.combo, gpcd: 'CHKCYCLE' }),
        column.create('비고', 'REMARK', { width: 110, align: 'center' }),
        column.create('판정방식', 'STDTP', { hidden: true }),
        column.create('하한', 'MINVAL', { hidden: true }),
        column.create('상한', 'MAXVAL', { hidden: true }),
        column.create('점검값구분', 'CHKVALTP', { hidden: true }),
    ]);

    // 2026-11-26 등록·수정 그리드: 순번 열 삭제, 점검주기 왼쪽에 점검기준, 점검값 오른쪽에 판정(자동판정, 화면 표시만)
    ItsGrid.Create('grid3', { isCheckBoxGrid: false, isSubTotalGrid: false }, [
        //column.create('순번', 'SORTNO', { width: 60, align: 'center' }),
        column.create('계획구분', 'PLANTP', { width: 60, hidden: true }),
        column.create('점검코드', 'CHKKNDCD', { width: 60, hidden: true }),
        column.create('순번', 'CHKSEQ', { hidden: true }),   // 2026-12-14
        column.create('점검명', 'CHKKNDNM', { width: 150, align: 'center' }),
        column.create('점검항목', 'CHKLOC', { width: 130, align: 'center', columnType: enumColumnTypes.combo, gpcd: 'CHKLOC' }),
        column.create('점검방법', 'CHKMTH', { width: 110, align: 'center', columnType: enumColumnTypes.combo, gpcd: 'CHKMTH' }),
        column.create('점검값구분', 'CHKVALTP', { width: 100, align: 'center', columnType: enumColumnTypes.combo, gpcd: 'CHKVALTP' }),
        column.create('점검기준', 'CHKSTD', { width: 130, align: 'center' }),
        column.create('점검주기', 'CHKCYCLE', { width: 100, align: 'center', columnType: enumColumnTypes.combo, gpcd: 'CHKCYCLE' }),
        column.create('점검값', 'CHKVALUE', { width: 100, align: 'center', readOnly: false }),   // 2026-12-17 숫자 항목은 칸을 누르면 바로 입력 (OK/NG 는 막음)
        column.create('판정', 'JUDGE', { width: 80, align: 'center' }),
        column.create('비고', 'REMARK', { width: 220, align: 'center', readOnly: false }),
        column.create('판정방식', 'STDTP', { hidden: true }),
        column.create('하한', 'MINVAL', { hidden: true }),
        column.create('상한', 'MAXVAL', { hidden: true }),
    ]);

    ItsGrid.Create('grid4', { isCheckBoxGrid: false, isSubTotalGrid: false }, [
        //column.create('순번', 'SORTNO', { width: 60, align: 'center' }),
        column.create('계획구분', 'PLANTP', { width: 60, hidden: true }),
        column.create('점검코드', 'CHKKNDCD', { width: 60, hidden: true }),
        column.create('순번', 'CHKSEQ', { hidden: true }),   // 2026-12-14
        column.create('점검명', 'CHKKNDNM', { width: 150, align: 'center' }),
        column.create('점검항목', 'CHKLOC', { width: 130, align: 'center', columnType: enumColumnTypes.combo, gpcd: 'CHKLOC' }),
        column.create('점검방법', 'CHKMTH', { width: 110, align: 'center', columnType: enumColumnTypes.combo, gpcd: 'CHKMTH' }),
        column.create('점검값구분', 'CHKVALTP', { width: 100, align: 'center', columnType: enumColumnTypes.combo, gpcd: 'CHKVALTP' }),
        column.create('점검기준', 'CHKSTD', { width: 130, align: 'center' }),
        column.create('점검주기', 'CHKCYCLE', { width: 100, align: 'center', columnType: enumColumnTypes.combo, gpcd: 'CHKCYCLE' }),
        column.create('점검값', 'CHKVALUE', { width: 100, align: 'center', readOnly: false }),   // 2026-12-17 숫자 항목은 칸을 누르면 바로 입력 (OK/NG 는 막음)
        column.create('판정', 'JUDGE', { width: 80, align: 'center' }),
        column.create('비고', 'REMARK', { width: 220, align: 'center', readOnly: false }),
        column.create('판정방식', 'STDTP', { hidden: true }),
        column.create('하한', 'MINVAL', { hidden: true }),
        column.create('상한', 'MAXVAL', { hidden: true }),
    ]);

    // 불합격은 빨간 굵은 글씨 (판정 칸)
    // 2026-12-16 직접 판정 항목(점검기준 해석 불가)의 판정 칸은 노란 바탕, 안 고른 '선택' 은 주황 글씨
    $.each(['grid2', 'grid3', 'grid4'], function (i, id) {
        ItsGrid.Get(id).formatItem.addHandler(function (s, e) {
            if (e.panel != s.cells || s.columns[e.col].binding != 'JUDGE') return;
            var judge = ItsGrid.GetValue(id, e.row, 'JUDGE');
            if (judge == '불합격') {
                e.cell.style.color = 'red';
                e.cell.style.fontWeight = 'bold';
            }
            if (id != 'grid2' && IS_MANUAL_JUDGE(id, e.row)) {
                e.cell.style.backgroundColor = '#FFF3C4';
                e.cell.style.cursor = 'pointer';
                if (judge == MANUAL_JUDGE_EMPTY) {
                    e.cell.style.color = '#E67E00';
                    e.cell.style.fontWeight = 'bold';
                }
            }
        });
    });

    // 2026-12-16 직접 판정 항목: 판정 칸을 누를 때마다 합격 ↔ 불합격 (처음 누르면 합격)
    $.each(['grid3', 'grid4'], function (i, id) {
        var flex = ItsGrid.Get(id);
        flex.hostElement.addEventListener('click', function (e) {
            var ht = flex.hitTest(e);
            if (ht.cellType != wijmo.grid.CellType.Cell || flex.columns[ht.col].binding != 'JUDGE') return;
            if (!IS_MANUAL_JUDGE(id, ht.row)) return;
            ItsGrid.SetValue(id, ht.row, 'JUDGE', ItsGrid.GetValue(id, ht.row, 'JUDGE') == '합격' ? '불합격' : '합격');
            flex.invalidate();
        });
    });

    // 2026-12-17 숫자 점검값은 칸을 누르면 바로 입력(키보드), 두 번 누르면 지금처럼 숫자 키패드
    BIND_CHKVALUE_EDIT('grid3');
    BIND_CHKVALUE_EDIT('grid4');

    // 작업장 '전체'를 기본으로 선택 (onChanged 에서 설비 버튼 조회)
    ItsCombo.SetValueByIndex('cmb_LINECD', 0);

    $('input#date_RANGEDATE_F').prop('disabled', true);
    $('input#date_RANGEDATE_T').prop('disabled', true);
    ItsFind.Disable('find_EMPCD');
    ItsButton.Disable('btn_SEARCH');
    ItsButton.Disable('btn_REG');
    ItsButton.Disable('btn_EDIT');
    ItsButton.Disable('btn_DELETE');
    ItsButton.Disable('btn_REMARK');
};
/**********************************************************************************************************************************************************************/
// 설비 선택

// 작업장 변경 시 공정·라인 콤보를 그 작업장 기준으로 바꾸고 설비 목록 다시 조회
ItsCombo.Event('cmb_LINECD').onChanged = function (value, oldValue) {
    ItsCombo.SetRef01('cmb_EQMTP', ItsCombo.GetValue('cmb_LINECD'));
    ItsCombo.SetValue('cmb_EQMTP', '', false);

    ItsCombo.SetRef01('cmb_EQMGROUP1', ItsCombo.GetValue('cmb_LINECD'), false);
    ItsCombo.SetRef02('cmb_EQMGROUP1', '');
    ItsCombo.SetValue('cmb_EQMGROUP1', '', false);

    LIST_EQMCD_BUTTON();
};

// 공정 변경 시 라인 콤보를 그 공정 기준으로 바꾸고 설비 목록 다시 조회
ItsCombo.Event('cmb_EQMTP').onChanged = function (value, oldValue) {
    ItsCombo.SetRef02('cmb_EQMGROUP1', ItsCombo.GetValue('cmb_EQMTP'));
    ItsCombo.SetValue('cmb_EQMGROUP1', '', false);

    LIST_EQMCD_BUTTON();
};

// 라인 변경 시 설비 목록 다시 조회
ItsCombo.Event('cmb_EQMGROUP1').onChanged = function (value, oldValue) {
    LIST_EQMCD_BUTTON();
};

// 상단 설비 버튼 목록 (작업장·공정·라인 조건)
LIST_EQMCD_BUTTON = function () {
    var maria = new ItsMaria('TAL0001_R05', 'LIST_EQMCD');
    maria.AddParam('LINECD', ItsCombo.GetValue('cmb_LINECD'));
    maria.AddParam('EQMTP', ItsCombo.GetValue('cmb_EQMTP'));
    maria.AddParam('EQMGROUP1', ItsCombo.GetValue('cmb_EQMGROUP1'));
    maria.CallProc();
    if (maria.isError) {
        maria.ShowErrMsg();
        return;
    }

    $('#EQM_LIST').empty();
    ItsGrid.Clear('grid1');
    ItsGrid.Clear('grid2');

    for (var i = 0; i < maria.store.Length(); i++) {
        var EQMCD = maria.store.data[i].EQMCD;
        var EQMNM = maria.store.data[i].EQMNM;
        // 2026-12-07 설비코드(FANO) 대신 라인명 / 설비중분류명 / 설비명
        var SUBTXT = [maria.store.data[i].LINENM, maria.store.data[i].EQMGROUP2NM]
            .filter(function (s) { return $.trim(String(s || '')) != ''; }).join(' / ');

        $('#EQM_LIST').append('<button class="eqm-btn" data-EQMCD="' + EQMCD + '">'
            + '<span class="eqm-cd">' + SUBTXT + '</span>'
            + '<span class="eqm-nm">' + EQMNM + '</span>'
            + '</button>');
    }

    if (maria.store.Length() == 0) {
        ItsMsg.Toast('조건에 맞는 설비가 없습니다.');
    }
};

// 설비 버튼 선택 시 버튼 활성화 후 실적 조회
$(document).on('click', '.eqm-btn', function () {
    $('.eqm-btn').removeClass('active');
    $(this).addClass('active');

    $('input#date_RANGEDATE_F').prop('disabled', false);
    $('input#date_RANGEDATE_T').prop('disabled', false);

    ItsFind.Enable('find_EMPCD');
    ItsButton.Enable('btn_SEARCH');
    ItsButton.Enable('btn_REG');
    ItsButton.Enable('btn_EDIT');
    ItsButton.Enable('btn_DELETE');
    ItsButton.Enable('btn_REMARK');

    SEARCH_LIST();
});
/**********************************************************************************************************************************************************************/
// 조회

// 선택한 설비의 일상점검 실적 조회
SEARCH_LIST = function () {
    ItsGrid.Clear('grid1');
    ItsGrid.Clear('grid2');

    var maria = new ItsMaria('TAL0001_R05', 'LIST_CHKRSTEQM');
    maria.AddParam('EQMCD', $('.eqm-btn.active').data('eqmcd'));
    maria.AddPanel('div1');
    maria.CallProc();
    if (maria.isError) {
        maria.ShowErrMsg();
        return;
    }

    ItsGrid.SetStore('grid1', maria.store);
    ItsMsg.Toast(ItsMsg.CommonMsg.SearchComplete(maria.store.Length()));
    ItsGrid.Get('grid1').autoSizeColumns();
};

// 조회 버튼
ItsButton.Event('btn_SEARCH').onClick = function () {
    SEARCH_LIST();
};

// 실적 선택 시 점검 항목 조회
ItsGrid.Event('grid1').onSelect = function (rowIndex) {
    var maria = new ItsMaria('TAL0001_R05', 'LIST_CHKRSTEQMKND');
    maria.AddParam('CHKRSTKEY', ItsGrid.GetValue('grid1', rowIndex, 'CHKRSTKEY'));
    maria.CallProc();
    if (maria.isError) {
        maria.ShowErrMsg();
        return;
    }

    ItsGrid.SetStore('grid2', maria.store);
    JUDGE_ALL('grid2');
    ItsGrid.Get('grid2').autoSizeColumns();
};

// 2026-11-26 자동판정. 2026-12-16 저장할 때 판정도 저장 (CHKRSTEQMKND.JUDGE)
//   수치 항목: 계획 판정범위(하한~상한) 안이면 합격, 밖이면 불합격 / OK·NG: OK 합격, NG 불합격
//   점검값이 없거나 판정범위가 없는 항목은 빈칸
function JUDGE_TEXT(id, row) {
    var raw = ItsGrid.GetValue(id, row, 'CHKVALUE');
    var val = $.trim(raw == null ? '' : String(raw));   // 2026-12-10 점검값 0 도 값으로 판정 (예전 '|| ""' 는 0 을 빈칸으로 봄)
    if (val == '') return '';
    var up = val.toUpperCase();
    if (up == 'OK') return '합격';
    if (up == 'NG') return '불합격';

    if (ItsGrid.GetValue(id, row, 'STDTP') != 'RANGE' || !/^-?\d+(\.\d+)?$/.test(val)) return '';
    var v = parseFloat(val);
    var min = String(ItsGrid.GetValue(id, row, 'MINVAL') || '');
    var max = String(ItsGrid.GetValue(id, row, 'MAXVAL') || '');
    if (min !== '' && v < parseFloat(min)) return '불합격';
    if (max !== '' && v > parseFloat(max)) return '불합격';
    return '합격';
}

// 2026-12-16 점검기준을 해석 못 한 숫자 항목 (판정방식 빈값 + 점검기준 있음): 작업자가 판정 칸을 눌러 고름
var MANUAL_JUDGE_EMPTY = '선택';   // 아직 판정을 안 고른 직접 판정 칸
function IS_MANUAL_JUDGE(id, row) {
    return ItsGrid.GetValue(id, row, 'CHKVALTP') == '01'
        && $.trim(String(ItsGrid.GetValue(id, row, 'STDTP') || '')) == ''
        && $.trim(String(ItsGrid.GetValue(id, row, 'CHKSTD') || '')) != '';
}

function JUDGE_ROW(id, row) {
    if (IS_MANUAL_JUDGE(id, row)) {
        // 고른 판정 유지 (처음 열 때는 저장된 판정 MANJUDGE Y/N), 안 골랐으면 '선택' (조회 그리드 grid2 는 빈칸)
        var cur = ItsGrid.GetValue(id, row, 'JUDGE');
        if (cur != '합격' && cur != '불합격') {
            var saved = ItsGrid.GetValue(id, row, 'MANJUDGE');
            cur = saved == 'Y' ? '합격' : (saved == 'N' ? '불합격' : (id == 'grid2' ? '' : MANUAL_JUDGE_EMPTY));
        }
        ItsGrid.SetValue(id, row, 'JUDGE', cur);
        return;
    }
    ItsGrid.SetValue(id, row, 'JUDGE', JUDGE_TEXT(id, row));
}

// 2026-12-16 저장 전: 직접 판정 항목은 판정을 골라야 함 (안 골랐으면 false)
function CHECK_MANUAL_JUDGE(id) {
    for (var i = 0; i < ItsGrid.Length(id); i++) {
        var j = ItsGrid.GetValue(id, i, 'JUDGE');
        if (IS_MANUAL_JUDGE(id, i) && j != '합격' && j != '불합격') {
            ItsMsg.Alert('[' + ItsGrid.GetValue(id, i, 'CHKKNDNM') + '] 판정을 선택하세요.\n(판정 칸을 누르면 합격 / 불합격)');
            return false;
        }
    }
    return true;
}

// 2026-12-16 저장할 판정 (자동판정·직접 판정 모두 Y/N, 판정 없는 줄은 빈값)
function MANUAL_JUDGE_VALUE(id, row) {
    JUDGE_ROW(id, row);   // 저장 직전 점검값으로 다시 판정 (직접 판정 항목은 고른 값 유지)
    var j = ItsGrid.GetValue(id, row, 'JUDGE');
    return j == '합격' ? 'Y' : (j == '불합격' ? 'N' : '');
}

function JUDGE_ALL(id) {
    for (var i = 0; i < ItsGrid.Length(id); i++) {
        JUDGE_ROW(id, i);
    }
}
/**********************************************************************************************************************************************************************/
// 점검 등록

// 점검 버튼: 설비그룹·설비의 최신 승인 일상점검 항목으로 등록 팝업 열기
ItsButton.Event('btn_REG').onClick = function () {
    var maria = new ItsMaria('TAL0001_R05', 'LIST_PLAN_ITEM');
    maria.AddParam('EQMCD', $('.eqm-btn.active').data('eqmcd'));
    maria.CallProc();
    if (maria.isError) {
        maria.ShowErrMsg();
        return;
    }

    ItsPage.InitData('pdiv1');
    ItsText.SetValue('pop1_txt_BASETIME', new Date().format('HH:mm'));   // 등록시간 기본값: 지금 시각
    ItsText.SetValue('pop1_txt_REVTEXT', maria.store.Length() > 0 && maria.store.data[0]["REVTEXT"] != undefined ? maria.store.data[0]["REVTEXT"] : '');   // 2026-11-26 계획 리비전번호
    // 2026-11-26 새 점검: OK/NG 항목(점검값구분 01 아님)은 OK 를 미리 넣음
    for (var i = 0; i < maria.store.Length(); i++) {
        var item = maria.store.data[i];
        if (item.CHKVALTP != '01' && $.trim(String(item.CHKVALUE || '')) == '') item.CHKVALUE = 'OK';
    }
    // 2026-12-07 [1] 점검라인·생산품목·위치사진
    var HEAD = maria.storeExtend1.Length() > 0 ? maria.storeExtend1.data[0] : {};
    ItsText.SetValue('pop1_txt_LINENM', HEAD.LINENM || '');
    ItsText.SetValue('pop1_txt_ITEMCD', HEAD.ITEMCD || '');
    ItsText.SetValue('pop1_txt_ITEMNM', HEAD.ITEMNM || '');
    ItsText.SetValue('pop1_txt_ITEMSPEC', HEAD.ITEMSPEC || '');
    POP1_IMGURL = HEAD.IMGURL || '';

    ItsGrid.SetStore('grid3', maria.store);
    JUDGE_ALL('grid3');
    ItsPop.Open('pop1');
};

// 2026-12-07 위치사진 보기
var POP1_IMGURL = '';
ItsButton.Event('pop1_btn_IMG').onClick = function () {
    if (POP1_IMGURL == '') {
        ItsMsg.Alert('등록된 위치사진이 없습니다.\n설비 일상점검 계획등록(PRD6001_R02)에서 등록하세요.');
        return;
    }
    $('#pop_IMGVIEW_BOX').html('<img src="' + POP1_IMGURL + '" />');
    ItsPop.Open('pop_IMGVIEW');
};

// 2026-12-17 숫자 점검값 칸 직접 입력: 누르면 편집(커서), 숫자만 받고 판정 다시 계산. OK/NG 항목은 편집 막음
function BIND_CHKVALUE_EDIT(id) {
    var flex = ItsGrid.Get(id);
    var isNum = function (row) { return ItsGrid.GetValue(id, row, 'CHKVALTP') == '01'; };

    flex.beginningEdit.addHandler(function (s, e) {
        if (s.columns[e.col].binding == 'CHKVALUE' && !isNum(e.row)) e.cancel = true;
    });
    flex.cellEditEnded.addHandler(function (s, e) {
        if (s.columns[e.col].binding != 'CHKVALUE') return;
        var raw = ItsGrid.GetValue(id, e.row, 'CHKVALUE');
        var v = $.trim(raw == null ? '' : String(raw));
        if (v != '' && !/^-?(\d+\.?\d*|\.\d+)$/.test(v)) {
            ItsMsg.Alert('점검값은 숫자만 입력하세요.');
            v = '';
        }
        ItsGrid.SetValue(id, e.row, 'CHKVALUE', v == '' ? '' : Number(v));
        JUDGE_ROW(id, e.row);
        flex.invalidate();
    });
    flex.hostElement.addEventListener('click', function (e) {
        var ht = flex.hitTest(e);
        if (ht.cellType != wijmo.grid.CellType.Cell || flex.columns[ht.col].binding != 'CHKVALUE') return;
        if (!isNum(ht.row) || flex.activeEditor) return;
        flex.select(ht.row, ht.col);
        flex.startEditing(true, ht.row, ht.col);   // 태블릿 키보드가 뜨도록 칸을 입력 상태로
    });
}

// 점검값 입력: 점검값구분이 숫자(01)면 숫자키패드, 아니면 OK/NG
ItsGrid.Event('grid3').onDoubleClick = function (rowIndex, field) {
    if (field == 'JUDGE' && IS_MANUAL_JUDGE('grid3', rowIndex)) return;   // 2026-12-16 직접 판정 칸은 누르기만 (키패드 안 열림)
    ItsGrid.Get('grid3').finishEditing(false);   // 2026-12-17 칸에 치던 값 먼저 확정
    KEYPAD_GRID = 'grid3';

    if (ItsGrid.GetValue('grid3', rowIndex, 'CHKVALTP') == '01') {
        ItsPop.Open('pop_NUM');
    } else {
        ItsPop.Open('pop_OK');
    }
};

// 등록 팝업 저장
ItsPop.Event('pop1').onAddBtnClick = function () {
    if (!CHECK_MANUAL_JUDGE('grid3')) return;   // 2026-12-16

    var maria = new ItsMaria('TAL0001_R05', 'ADD_CHKRSTEQM');
    maria.AddPanel('pdiv1');
    maria.AddParam('EQMCD', $('.eqm-btn.active').data('eqmcd'));
    maria.AddParam('REVCD', ItsGrid.GetValue('grid3', 0, 'REVCD'));
    maria.AddParam('GRPREVCD', ItsGrid.GetValue('grid3', 0, 'GRPREVCD'));

    for (var i = 0; i < ItsGrid.Length('grid3'); i++) {
        maria.AddList('PLANTP_LIST', ItsGrid.GetValue('grid3', i, 'PLANTP'));
        maria.AddList('CHKKNDCD_LIST', ItsGrid.GetValue('grid3', i, 'CHKKNDCD'));
        maria.AddList('CHKSEQ_LIST', ItsGrid.GetValue('grid3', i, 'CHKSEQ'));
        maria.AddList('CHKVALUE_LIST', ItsGrid.GetValue('grid3', i, 'CHKVALUE'));
        maria.AddList('REMARK_LIST', ItsGrid.GetValue('grid3', i, 'REMARK'));
        maria.AddList('JUDGE_LIST', MANUAL_JUDGE_VALUE('grid3', i));   // 2026-12-16 직접 판정
    }

    maria.CallProc();
    if (maria.isError) {
        maria.ShowErrMsg();
        return;
    }

    ItsPop.Close('pop1');
    ItsMsg.Toast(ItsMsg.CommonMsg.SaveComplete());
    SEARCH_LIST();
};

// 등록 팝업 닫기
ItsPop.Event('pop1').onCancelBtnClick = function () {
    ItsPop.Close('pop1');
};
/**********************************************************************************************************************************************************************/
// 점검 수정

// 수정 버튼: 선택한 실적으로 수정 팝업 열기
ItsButton.Event('btn_EDIT').onClick = function () {
    var CHKRSTKEY = ItsGrid.GetValue('grid1', ItsGrid.GetCurrentIndex('grid1'), 'CHKRSTKEY');
    if (!CHKRSTKEY) {
        ItsMsg.Toast('수정할 점검 실적을 선택하세요.');
        return;
    }

    var maria = new ItsMaria('TAL0001_R05', 'LIST_CHKRSTEQM_EDIT');
    maria.AddParam('CHKRSTKEY', CHKRSTKEY);
    maria.CallProc();
    if (maria.isError) {
        maria.ShowErrMsg();
        return;
    }

    ItsGrid.SetStore('grid4', maria.store);
    JUDGE_ALL('grid4');
    ItsDate.SetValue('pop2_date_BASEDATE', maria.store.data[0]["BASEDATE"]);
    ItsFind.SetValue('pop2_find_EMPCD', maria.store.data[0]["EMPCD"]);
    ItsDate.SetValue('pop2_date_REGDATE', maria.store.data[0]["DATE"]);
    ItsText.SetValue('pop2_txt_BASETIME', maria.store.data[0]["TIME"]);
    ItsText.SetValue('pop2_txt_REVTEXT', maria.store.data[0]["REVTEXT"] == undefined ? '' : maria.store.data[0]["REVTEXT"]);   // 2026-11-26 그 점검에 쓴 계획 리비전번호

    ItsPop.Open('pop2');
};

// 점검값 수정: 점검값구분이 숫자(01)면 숫자키패드, 아니면 OK/NG
ItsGrid.Event('grid4').onDoubleClick = function (rowIndex, field) {
    if (field == 'JUDGE' && IS_MANUAL_JUDGE('grid4', rowIndex)) return;   // 2026-12-16 직접 판정 칸은 누르기만 (키패드 안 열림)
    ItsGrid.Get('grid4').finishEditing(false);   // 2026-12-17 칸에 치던 값 먼저 확정
    KEYPAD_GRID = 'grid4';

    if (ItsGrid.GetValue('grid4', rowIndex, 'CHKVALTP') == '01') {
        ItsPop.Open('pop_NUM');
    } else {
        ItsPop.Open('pop_OK');
    }
};

// 수정 팝업 저장
ItsPop.Event('pop2').onAddBtnClick = function () {
    if (!CHECK_MANUAL_JUDGE('grid4')) return;   // 2026-12-16

    var maria = new ItsMaria('TAL0001_R05', 'SAVE_CHKRSTEQM');
    maria.AddPanel('pdiv2');
    maria.AddParam('EQMCD', $('.eqm-btn.active').data('eqmcd'));
    maria.AddParam('CHKRSTKEY', ItsGrid.GetValue('grid1', ItsGrid.GetCurrentIndex('grid1'), 'CHKRSTKEY'));

    for (var i = 0; i < ItsGrid.Length('grid4'); i++) {
        maria.AddList('PLANTP_LIST', ItsGrid.GetValue('grid4', i, 'PLANTP'));
        maria.AddList('CHKKNDCD_LIST', ItsGrid.GetValue('grid4', i, 'CHKKNDCD'));
        maria.AddList('CHKSEQ_LIST', ItsGrid.GetValue('grid4', i, 'CHKSEQ'));
        maria.AddList('CHKVALUE_LIST', ItsGrid.GetValue('grid4', i, 'CHKVALUE'));
        maria.AddList('REMARK_LIST', ItsGrid.GetValue('grid4', i, 'REMARK'));
        maria.AddList('JUDGE_LIST', MANUAL_JUDGE_VALUE('grid4', i));   // 2026-12-16 직접 판정
    }

    maria.CallProc();
    if (maria.isError) {
        maria.ShowErrMsg();
        return;
    }

    ItsPop.Close('pop2');
    ItsMsg.Toast(ItsMsg.CommonMsg.SaveComplete());
    SEARCH_LIST();
};

// 수정 팝업 닫기
ItsPop.Event('pop2').onCancelBtnClick = function () {
    ItsPop.Close('pop2');
};
/**********************************************************************************************************************************************************************/
// 점검값 입력 팝업 (등록·수정 공용, KEYPAD_GRID 에 값 반영)

ItsButton.Event('btn_DOT_TAL0001_R05').onClick = function () {
    var GOODQTY = ItsText.GetValue('txt_GOODQTY_TAL0001_R05');
    if (GOODQTY == '') {
        ItsNum.SetValue('txt_GOODQTY_TAL0001_R05', '0.');
    }
    else {
        ItsNum.SetValue('txt_GOODQTY_TAL0001_R05', GOODQTY + '.');
    }
};
// 2026-12-10 숫자 버튼: 빈 칸에서도 0 입력 가능, "0" 뒤 숫자는 "05" 가 아니라 "5"
function KEYPAD_APPEND(ch) {
    var GOODQTY = ItsText.GetValue('txt_GOODQTY_TAL0001_R05');
    ItsNum.SetValue('txt_GOODQTY_TAL0001_R05', GOODQTY == '0' ? ch : GOODQTY + ch);
}
ItsButton.Event('btn_1_TAL0001_R05').onClick = function () { KEYPAD_APPEND('1'); };
ItsButton.Event('btn_2_TAL0001_R05').onClick = function () { KEYPAD_APPEND('2'); };
ItsButton.Event('btn_3_TAL0001_R05').onClick = function () { KEYPAD_APPEND('3'); };
ItsButton.Event('btn_4_TAL0001_R05').onClick = function () { KEYPAD_APPEND('4'); };
ItsButton.Event('btn_5_TAL0001_R05').onClick = function () { KEYPAD_APPEND('5'); };
ItsButton.Event('btn_6_TAL0001_R05').onClick = function () { KEYPAD_APPEND('6'); };
ItsButton.Event('btn_7_TAL0001_R05').onClick = function () { KEYPAD_APPEND('7'); };
ItsButton.Event('btn_8_TAL0001_R05').onClick = function () { KEYPAD_APPEND('8'); };
ItsButton.Event('btn_9_TAL0001_R05').onClick = function () { KEYPAD_APPEND('9'); };
ItsButton.Event('btn_0_TAL0001_R05').onClick = function () { KEYPAD_APPEND('0'); };
ItsButton.Event('btn_DEL_TAL0001_R05').onClick = function () {
    var GOODQTY = ItsText.GetValue('txt_GOODQTY_TAL0001_R05');
    if (GOODQTY.length != 0) {
        ItsNum.SetValue('txt_GOODQTY_TAL0001_R05', GOODQTY.substring(0, GOODQTY.length - 1));
    }
};
ItsButton.Event('btn_CLEAR_TAL0001_R05').onClick = function () {
    ItsText.SetValue('txt_GOODQTY_TAL0001_R05', '');
};

// 숫자 점검값 반영 (등록)
ItsButton.Event('btn_ADDRST_TAL0001_R05').onClick = function () {
    // 2026-12-10 빈 칸으로 등록하면 빈 값 (ItsNum.GetValue 는 빈 칸을 0 으로 돌려줘서 0 이 들어갔음), 끝의 소수점은 뗌
    var value = ItsText.GetValue('txt_GOODQTY_TAL0001_R05').replace(/[^0-9.-]/g, '').replace(/\.$/, '');
    ItsGrid.SetValue(KEYPAD_GRID, ItsGrid.GetCurrentIndex(KEYPAD_GRID), 'CHKVALUE', value == '' ? '' : Number(value));
    JUDGE_ROW(KEYPAD_GRID, ItsGrid.GetCurrentIndex(KEYPAD_GRID));
    ItsPop.Close('pop_NUM');
    ItsText.SetValue('txt_GOODQTY_TAL0001_R05', '');
};

// OK/NG 점검값 반영
ItsButton.Event('btn_OK_TAL0001_R05').onClick = function () {
    ItsGrid.SetValue(KEYPAD_GRID, ItsGrid.GetCurrentIndex(KEYPAD_GRID), 'CHKVALUE', 'OK');
    JUDGE_ROW(KEYPAD_GRID, ItsGrid.GetCurrentIndex(KEYPAD_GRID));
    ItsPop.Close('pop_OK');
};
ItsButton.Event('btn_NG_TAL0001_R05').onClick = function () {
    ItsGrid.SetValue(KEYPAD_GRID, ItsGrid.GetCurrentIndex(KEYPAD_GRID), 'CHKVALUE', 'NG');
    JUDGE_ROW(KEYPAD_GRID, ItsGrid.GetCurrentIndex(KEYPAD_GRID));
    ItsPop.Close('pop_OK');
};
/**********************************************************************************************************************************************************************/
// 삭제

ItsButton.Event('btn_DELETE').onClick = function () {
    var CHKRSTKEY = ItsGrid.GetValue('grid1', ItsGrid.GetCurrentIndex('grid1'), 'CHKRSTKEY');
    if (!CHKRSTKEY) {
        ItsMsg.Toast('삭제할 점검 실적을 선택하세요.');
        return;
    }

    ItsMsg.Confirm('선택한 점검 실적을 삭제하시겠습니까?', function () {
        var maria = new ItsMaria('TAL0001_R05', 'DELETE_CHKRSTEQM');
        maria.AddParam('CHKRSTKEY', CHKRSTKEY);
        maria.AddParam('EQMCD', $('.eqm-btn.active').data('eqmcd'));
        maria.CallProc();
        if (maria.isError) {
            maria.ShowErrMsg();
            return;
        }

        ItsMsg.Toast(ItsMsg.CommonMsg.DeleteComplete());
        SEARCH_LIST();
    });
};
/**********************************************************************************************************************************************************************/
// 문제점/조치사항

ItsButton.Event('btn_REMARK').onClick = function () {
    var CHKRSTKEY = ItsGrid.GetValue('grid1', ItsGrid.GetCurrentIndex('grid1'), 'CHKRSTKEY');
    if (!CHKRSTKEY) {
        ItsMsg.Toast('점검 실적을 선택하세요.');
        return;
    }

    var maria = new ItsMaria('TAL0001_R05', 'LIST_ERR');
    maria.AddParam('CHKRSTKEY', CHKRSTKEY);
    maria.AddParam('EQMCD', $('.eqm-btn.active').data('eqmcd'));
    maria.CallProc();
    if (maria.isError) {
        maria.ShowErrMsg();
        return;
    }

    ItsTextArea.SetValue('txtArea_PROBLEM', maria.store.data[0]["PROBLEM"]);
    ItsTextArea.SetValue('txtArea_SOLUTION', maria.store.data[0]["SOLUTION"]);
    ItsPop.Open('pop_PROB_SOL');
};

ItsPop.Event('pop_PROB_SOL').onAddBtnClick = function () {
    var maria = new ItsMaria('TAL0001_R05', 'SAVE_ERR');
    maria.AddParam('CHKRSTKEY', ItsGrid.GetValue('grid1', ItsGrid.GetCurrentIndex('grid1'), 'CHKRSTKEY'));
    maria.AddParam('EQMCD', $('.eqm-btn.active').data('eqmcd'));
    maria.AddParam('PROBLEM', ItsTextArea.GetValue('txtArea_PROBLEM'));
    maria.AddParam('SOLUTION', ItsTextArea.GetValue('txtArea_SOLUTION'));
    maria.CallProc();
    if (maria.isError) {
        maria.ShowErrMsg();
        return;
    }

    ItsPop.Close('pop_PROB_SOL');
    ItsMsg.Toast(ItsMsg.CommonMsg.SaveComplete());
};

ItsPop.Event('pop_PROB_SOL').onCancelBtnClick = function () {
    ItsPop.Close('pop_PROB_SOL');
};
/**********************************************************************************************************************************************************************/
