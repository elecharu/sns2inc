/// <reference path="../../Script/reference.js" />

// 2026-12-03 점검 등록 팝업 점검항목 선택 모드 (정기점검 계획 없는 설비)
var ITEM_SELECT = false;

// 설비 목록·예방보전 이력·점검항목 그리드
ItsPage.Load = function () {
    ItsGrid.Create('grid1', { isCheckBoxGrid: false, isSubTotalGrid: false }, [
        column.create('작업장', 'LINECD', { width: 110, align: 'center', columnType: enumColumnTypes.combo, gpcd: 'LINECD', readOnly: true }),
        column.create('공정', 'EQMTP', { width: 90, align: 'center', columnType: enumColumnTypes.combo, gpcd: 'FM100', readOnly: true }),
        column.create('라인', 'EQMGROUP1', { width: 90, align: 'center', columnType: enumColumnTypes.combo, gpcd: 'FM113', readOnly: true }),
        column.create('설비번호', 'EQMCD', { width: 110, align: 'center', readOnly: true }),
        column.create('설비명', 'EQMNM', { width: 170, readOnly: true }),
        //column.create('공장', 'FACTORYCD', { width: 100, align: 'center', columnType: enumColumnTypes.combo, gpcd: 'FACTORYCD', readOnly: true }),
    ]);

    ItsGrid.Create('grid2', { isCheckBoxGrid: false, isSubTotalGrid: false }, [
        column.create('점검일자', 'BASEDATE', { width: 100, align: 'center', readOnly: true }),
        column.create('점검자', 'EMPNM', { width: 90, align: 'center', readOnly: true }),
        column.create('문제점', 'PROBLEM', { width: 200, readOnly: true, multiLine: true }),
        column.create('조치사항', 'SOLUTION', { width: 200, readOnly: true, multiLine: true }),
        column.create('승인자', 'APRVEMPNM', { width: 80, align: 'center', readOnly: true }),
        column.create('승인일시', 'APRVTIME', { width: 130, align: 'center', readOnly: true }),
        column.create('등록일시', 'RTIME', { width: 130, align: 'center', readOnly: true }),
        column.create('실적키', 'CHKRSTKEY', { hidden: true }),
        column.create('점검자코드', 'EMPCD', { hidden: true }),
    ]);

    ItsGrid.Create('grid3', { isCheckBoxGrid: false, isSubTotalGrid: false }, [
        column.create('구분', 'PLANTPNM', { width: 70, align: 'center', readOnly: true }),
        column.create('적용 REV', 'REVNM', { width: 80, align: 'center', readOnly: true }),
        column.create('점검코드', 'CHKKNDCD', { width: 80, align: 'center', readOnly: true }),
        column.create('점검명', 'CHKKNDNM', { width: 220, readOnly: true }),
        column.create('점검항목', 'CHKLOC', { width: 100, columnType: enumColumnTypes.combo, gpcd: 'CHKLOC', readOnly: true }),
        column.create('점검방법', 'CHKMTH', { width: 80, columnType: enumColumnTypes.combo, gpcd: 'CHKMTH', readOnly: true }),
        column.create('점검값구분', 'CHKVALTP', { width: 80, columnType: enumColumnTypes.combo, gpcd: 'CHKVALTP', readOnly: true }),
        column.create('점검값', 'CHKVALUE', { width: 80, align: 'center', readOnly: true }),
        column.create('특이사항', 'REMARK', { width: 230, readOnly: true }),
    ]);

    // 2026-12-03 계획 없는 설비 점검항목 선택 컬럼 추가 (선택 모드에서만 표시), 특이사항 남은 폭 사용
    ItsGrid.Create('grid4', { isCheckBoxGrid: false, isSubTotalGrid: false }, [
        column.create('선택', 'SELYN', { width: 45, columnType: enumColumnTypes.check, readOnly: false }),
        column.create('구분', 'PLANTPNM', { width: 70, align: 'center', readOnly: true }),
        column.create('적용 REV', 'REVNM', { width: 80, align: 'center', readOnly: true }),
        column.create('계획구분키', 'PLANTP', { hidden: true }),
        column.create('점검코드', 'CHKKNDCD', { width: 80, align: 'center', readOnly: true }),
        column.create('점검명', 'CHKKNDNM', { width: 220, readOnly: true }),
        column.create('점검항목', 'CHKLOC', { width: 100, columnType: enumColumnTypes.combo, gpcd: 'CHKLOC', readOnly: true }),
        column.create('점검방법', 'CHKMTH', { width: 80, columnType: enumColumnTypes.combo, gpcd: 'CHKMTH', readOnly: true }),
        column.create('점검값구분', 'CHKVALTP', { width: 80, columnType: enumColumnTypes.combo, gpcd: 'CHKVALTP', readOnly: true }),
        column.create('점검값', 'CHKVALUE', { width: 80, align: 'center', readOnly: false }),
        column.create('특이사항', 'REMARK', { width: '*', readOnly: false }),
    ]);

    ItsGrid.Get('grid2').autoRowHeights = true;
    SET_SELALL_HEADER();
    ItsDateRange.SetInitValueFrom('date_SEARCH', ItsHelper.GetYearMonthDay());
    ItsDateRange.SetInitValueTo('date_SEARCH', ItsHelper.GetYearMonthDay());
};

// 2026-12-03 선택 컬럼 머리글 전체선택 체크박스 (분류 필터로 보이는 항목 기준, 일부 선택은 중간 표시)
function SET_SELALL_HEADER() {
    var grid4 = ItsGrid.Get('grid4');
    grid4.columns[ItsGrid.$colIndex('grid4', 'SELYN')].allowSorting = false;

    grid4.formatItem.addHandler(function (s, e) {
        if (e.panel !== s.columnHeaders || s.columns[e.col].binding !== 'SELYN') return;

        var selCnt = 0;
        for (var i = 0; i < s.rows.length; i++) {
            if (s.rows[i].dataItem && s.rows[i].dataItem.SELYN === true) selCnt++;
        }
        e.cell.innerHTML = '<input type="checkbox" class="selall-check" style="cursor:pointer" />';
        var cb = e.cell.firstChild;
        cb.checked = s.rows.length > 0 && selCnt === s.rows.length;
        cb.indeterminate = selCnt > 0 && selCnt < s.rows.length;
    });

    grid4.hostElement.addEventListener('click', function (e) {
        if (!e.target.classList || !e.target.classList.contains('selall-check')) return;
        grid4.finishEditing();
        var isCheck = e.target.checked;
        for (var i = 0; i < grid4.rows.length; i++) {
            var row = grid4.rows[i].dataItem;
            if (!row) continue;
            row.SELYN = isCheck;
            SET_SEL_COLOR(row);
        }
        grid4.refresh();
        SET_SELCNT();
    });
}

// 작업장 변경 시 공정·라인 콤보를 그 작업장 기준으로 변경
ItsCombo.Event('cmb_LINECD').onChanged = function (value, oldValue) {
    ItsCombo.SetRef01('cmb_EQMTP', ItsCombo.GetValue('cmb_LINECD'));
    ItsCombo.SetValue('cmb_EQMTP', '', false);

    ItsCombo.SetRef01('cmb_EQMGROUP1', ItsCombo.GetValue('cmb_LINECD'), false);
    ItsCombo.SetRef02('cmb_EQMGROUP1', '');
    ItsCombo.SetValue('cmb_EQMGROUP1', '', false);
};

// 공정 변경 시 라인 콤보를 그 공정 기준으로 변경
ItsCombo.Event('cmb_EQMTP').onChanged = function (value, oldValue) {
    ItsCombo.SetRef02('cmb_EQMGROUP1', ItsCombo.GetValue('cmb_EQMTP'));
    ItsCombo.SetValue('cmb_EQMGROUP1', '', false);
};

// 설비 목록 조회
ItsButton.EventSearch = function () {
    var maria = new ItsMaria('EQM1001_R07', 'LIST_EQMCD');
    maria.AddPanel('sdiv1');
    maria.CallProc();
    if (maria.isError) {
        maria.ShowErrMsg();
        return;
    }

    // 2026-12-01 설비 목록 그리드 바인딩 누락 복구 (이력·항목 초기화 후 바인딩해 첫 행 설비 이력 표시)
    // 2026-12-03 정기점검 계획 컬럼 삭제
    CLEAR_PM();
    ItsGrid.SetStore('grid1', maria.store);
    ItsGrid.Get('grid1').autoSizeColumns();
    ItsMsg.Toast(ItsMsg.CommonMsg.SearchComplete(maria.store.Length()));
};

// 설비 선택 시 예방보전 이력 조회
ItsGrid.Event('grid1').onSelect = function (rowIndex) {
    SEARCH_PM(rowIndex);
};

// 설비 행의 예방보전 이력 조회 (첫 행의 점검항목 표시)
function SEARCH_PM(rowIndex) {
    var eqmCd = rowIndex >= 0 && rowIndex < ItsGrid.Length('grid1') ? ItsGrid.GetValue('grid1', rowIndex, 'EQMCD') : '';
    if (!eqmCd) {
        CLEAR_PM();
        return;
    }

    ItsLabel.SetText('lbl_PM', '■ 예방보전 이력 : ' + eqmCd + ' ' + ItsGrid.GetValue('grid1', rowIndex, 'EQMNM'));

    var maria = new ItsMaria('EQM1001_R07', 'LIST_CHKRST');
    maria.AddPanel('sdiv1');
    maria.AddParam('EQMCD', eqmCd);
    maria.CallProc();
    if (maria.isError) {
        maria.ShowErrMsg();
        return;
    }
    ItsGrid.SetStore('grid2', maria.store);
    ItsGrid.Get('grid2').autoSizeColumns();

    var rstIdx = ItsGrid.Length('grid2') > 0 ? 0 : -1;
    if (rstIdx >= 0) {
        ItsGrid.SelectRow('grid2', rstIdx);
    }
    SEARCH_ITEM(rstIdx);
}

// 이력 선택 시 점검항목 결과 조회
ItsGrid.Event('grid2').onSelect = function (rowIndex) {
    SEARCH_ITEM(rowIndex);
};

// 이력 행의 점검항목 결과 조회 (NG 행 강조)
function SEARCH_ITEM(rowIndex) {
    ItsGrid.Clear('grid3');
    var rstKey = rowIndex >= 0 && rowIndex < ItsGrid.Length('grid2') ? ItsGrid.GetValue('grid2', rowIndex, 'CHKRSTKEY') : '';
    if (!rstKey) {
        return;
    }

    var maria = new ItsMaria('EQM1001_R07', 'LIST_CHKRSTKND');
    maria.AddParam('CHKRSTKEY', rstKey);
    maria.CallProc();
    if (maria.isError) {
        maria.ShowErrMsg();
        return;
    }
    SET_NG_COLOR(maria.store.data);
    ItsGrid.SetStore('grid3', maria.store);
    ItsGrid.Get('grid3').autoSizeColumns();
}

// NG 점검값 행 배경색
function SET_NG_COLOR(arrRow) {
    for (var i = 0; i < arrRow.length; i++) {
        arrRow[i].BACKGROUND = arrRow[i].CHKVALUE == 'NG' ? 'MISTYROSE' : '';
    }
}

// 설비 미선택 상태로 이력·항목 영역 초기화
function CLEAR_PM() {
    ItsGrid.Clear('grid2');
    ItsGrid.Clear('grid3');
    // 2026-12-01 제목 안내 문구 제거
    ItsLabel.SetText('lbl_PM', '■ 예방보전 이력');
}

// 좌측 그리드에서 선택한 설비번호
function GET_EQMCD() {
    var idx = ItsGrid.GetCurrentIndex('grid1');
    if (ItsGrid.Length('grid1') == 0 || idx < 0) {
        return '';
    }
    return ItsGrid.GetValue('grid1', idx, 'EQMCD');
}

// 점검 등록 팝업 (설비의 최신 정기점검 계획 항목, 오늘·로그인 사원 기본값)
// 2026-12-03 계획 없는 설비는 설비점검항목 전체를 띄워 점검할 항목 선택 (계획 REV 빈 값)
ItsButton.Event('btn_PM_ADD').onClick = function () {
    var maria = new ItsMaria('EQM1001_R07', 'LIST_PLAN_ITEM');
    maria.AddParam('EQMCD', GET_EQMCD());
    maria.AddParam('BASEDATE', ItsHelper.GetYearMonthDay());
    maria.CallProc();
    if (maria.isError) {
        maria.ShowErrMsg();
        return;
    }

    var firstRow = maria.store.data[0] || {};
    var isSelect = !firstRow['GRPREVCD'] && !firstRow['EQMREVCD'];

    ItsPage.InitData('pdiv1');
    ItsText.SetValue('pop1_txt_EQMCD', GET_EQMCD());
    ItsText.SetValue('pop1_txt_EQMNM', ItsGrid.GetValue('grid1', ItsGrid.GetCurrentIndex('grid1'), 'EQMNM'));
    ItsText.SetValue('pop1_txt_GRPREVCD', firstRow['GRPREVCD'] || '');
    ItsText.SetValue('pop1_txt_REVCD', firstRow['EQMREVCD'] || '');
    ItsDate.SetValue('pop1_date_BASEDATE', ItsHelper.GetYearMonthDay());
    ItsFind.SetValue('pop1_find_EMPCD', ItsPage.EMPCD);
    SET_ITEM_MODE(isSelect, maria.store);
    ItsPop.Open('pop1');
    ItsGrid.Get('grid4').autoSizeColumns();
};

// 점검항목 그리드 모드 (계획 항목: 전부 입력 / 선택 모드: 체크한 항목만 입력·저장, 점검항목 분류 필터·선택 수 표시)
function SET_ITEM_MODE(isSelect, store) {
    var grid4 = ItsGrid.Get('grid4');
    ITEM_SELECT = isSelect;

    store.data.forEach(function (row) {
        row.SELYN = false;
        row.BACKGROUND = '';
        row.FOREGROUND = isSelect ? '#8C8C8C' : '';
    });
    ItsGrid.SetStore('grid4', store);
    grid4.columns[ItsGrid.$colIndex('grid4', 'SELYN')].visible = isSelect;
    ItsCombo.SetValue('pdiv2_cmb_CHKLOC', '', false);

    if (isSelect) {
        ItsLabel.SetText('pdiv2_lbl_ITEM', '■ 점검항목 선택');
        ItsCombo.Show('pdiv2_cmb_CHKLOC');
        ItsLabel.Show('pdiv2_lbl_SELCNT');
        SET_SELCNT();
    } else {
        ItsLabel.SetText('pdiv2_lbl_ITEM', '■ 점검항목 (설비 정기점검 계획 항목, OK/NG 항목은 OK·NG, 숫자 항목은 숫자 입력)');
        ItsCombo.Hide('pdiv2_cmb_CHKLOC');
        ItsLabel.Hide('pdiv2_lbl_SELCNT');
    }
}

// 선택 모드 선택 수 표시
function SET_SELCNT() {
    var arrRow = ItsGrid.Get('grid4').itemsSource;
    var selCnt = arrRow.filter(function (row) { return row.SELYN === true; }).length;
    ItsLabel.SetText('pdiv2_lbl_SELCNT', '선택 ' + selCnt + ' / ' + arrRow.length);
}

// 선택 모드 행 표시 (선택 행 강조, 미선택 행 흐리게)
function SET_SEL_COLOR(row) {
    row.BACKGROUND = row.SELYN === true ? '#E8F1FB' : '';
    row.FOREGROUND = row.SELYN === true ? '' : '#8C8C8C';
}

// 점검항목 분류 필터 (선택 모드)
ItsCombo.Event('pdiv2_cmb_CHKLOC').onChanged = function (value, oldValue) {
    var grid4 = ItsGrid.Get('grid4');
    grid4.finishEditing();
    grid4.collectionView.filter = value ? function (row) { return row.CHKLOC == value; } : null;
};

// 선택한 이력 수정 팝업
ItsButton.Event('btn_PM_EDIT').onClick = function () {
    OPEN_PM_EDIT(ItsGrid.GetCurrentIndex('grid2'));
};

// 이력 더블클릭 시 수정 팝업
ItsGrid.Event('grid2').onDoubleClick = function (rowIndex, field) {
    OPEN_PM_EDIT(rowIndex);
};

// 수정 팝업에 이력·점검항목 표시 (승인된 이력은 안내만)
function OPEN_PM_EDIT(rowIndex) {
    if (!GET_EQMCD()) {
        ItsMsg.Alert('좌측에서 사용 중인 설비를 선택해주세요.');
        return;
    }
    if (ItsGrid.Length('grid2') == 0 || rowIndex < 0) {
        ItsMsg.Alert('수정할 예방보전 이력을 선택해주세요.');
        return;
    }
    if (ItsGrid.GetValue('grid2', rowIndex, 'APRVTIME')) {
        ItsMsg.Alert('승인된 예방보전 이력은 수정할 수 없습니다.\n설비점검 이력에서 승인취소 후 처리해주세요.');
        return;
    }

    var rstKey = ItsGrid.GetValue('grid2', rowIndex, 'CHKRSTKEY');
    var maria = new ItsMaria('EQM1001_R07', 'LIST_CHKRSTKND');
    maria.AddParam('CHKRSTKEY', rstKey);
    maria.CallProc();
    if (maria.isError) {
        maria.ShowErrMsg();
        return;
    }

    ItsPage.InitData('pdiv1');
    ItsText.SetValue('pop1_txt_EQMCD', GET_EQMCD());
    ItsText.SetValue('pop1_txt_EQMNM', ItsGrid.GetValue('grid1', ItsGrid.GetCurrentIndex('grid1'), 'EQMNM'));
    ItsText.SetValue('pop1_txt_CHKRSTKEY', rstKey);
    ItsDate.SetValue('pop1_date_BASEDATE', ItsGrid.GetValue('grid2', rowIndex, 'BASEDATE'));
    ItsFind.SetValue('pop1_find_EMPCD', ItsGrid.GetValue('grid2', rowIndex, 'EMPCD'));
    ItsTextArea.SetValue('pop1_txtarea_PROBLEM', ItsGrid.GetValue('grid2', rowIndex, 'PROBLEM'));
    ItsTextArea.SetValue('pop1_txtarea_SOLUTION', ItsGrid.GetValue('grid2', rowIndex, 'SOLUTION'));
    SET_ITEM_MODE(false, maria.store);
    ItsPop.Open('pop1');
    ItsGrid.Get('grid4').autoSizeColumns();
}

// 선택한 이력 삭제
ItsButton.Event('btn_PM_DEL').onClick = function () {
    var idx = ItsGrid.GetCurrentIndex('grid2');
    if (!GET_EQMCD()) {
        ItsMsg.Alert('좌측에서 사용 중인 설비를 선택해주세요.');
        return;
    }
    if (ItsGrid.Length('grid2') == 0 || idx < 0) {
        ItsMsg.Alert('삭제할 예방보전 이력을 선택해주세요.');
        return;
    }

    ItsMsg.Confirm('[' + GET_EQMCD() + '] ' + ItsGrid.GetValue('grid2', idx, 'BASEDATE') + ' 예방보전 이력을 삭제하시겠습니까?', function () {
        var maria = new ItsMaria('EQM1001_R07', 'DELETE_CHKRST');
        maria.AddParam('EQMCD', GET_EQMCD());
        maria.AddParam('CHKRSTKEY', ItsGrid.GetValue('grid2', idx, 'CHKRSTKEY'));
        maria.CallProc();
        if (maria.isError) {
            maria.ShowErrMsg();
            return;
        }
        ItsMsg.Toast(ItsMsg.CommonMsg.DeleteComplete());
        SEARCH_PM(ItsGrid.GetCurrentIndex('grid1'));
    });
};

// 점검값 입력 보정 (OK/NG 항목은 OK·NG, 숫자 항목은 숫자, 문자 항목은 그대로)
function CHECK_CHKVALUE(gridId, rowIndex) {
    var valTp = ItsGrid.GetValue(gridId, rowIndex, 'CHKVALTP');
    var val = (ItsGrid.GetValue(gridId, rowIndex, 'CHKVALUE') || '').toString().trim();

    if (valTp === '03') {
        val = val.toUpperCase();
        ItsGrid.SetValue(gridId, rowIndex, 'CHKVALUE', (val === 'OK' || val === 'NG') ? val : '');
    } else if (valTp === '01') {
        ItsGrid.SetValue(gridId, rowIndex, 'CHKVALUE', /^-?\d+(\.\d+)?$/.test(val) ? val : '');
    } else {
        ItsGrid.SetValue(gridId, rowIndex, 'CHKVALUE', val);
    }
}

// 점검값 입력 시 형식 보정, 선택 모드는 점검값 입력하면 자동 선택·선택 행 표시
ItsGrid.Event('grid4').onChanged = function (rowIndex, field) {
    if (field === 'CHKVALUE') CHECK_CHKVALUE('grid4', rowIndex);
    if (!ITEM_SELECT || (field !== 'CHKVALUE' && field !== 'SELYN')) return;

    var row = ItsGrid.Get('grid4').rows[rowIndex].dataItem;
    if (field === 'CHKVALUE' && row.CHKVALUE) row.SELYN = true;
    SET_SEL_COLOR(row);
    ItsGrid.Get('grid4').refresh();
    SET_SELCNT();
};

// OK/NG 항목 중 비어 있는 점검값을 OK로 채움 (선택 모드는 선택한 항목만)
ItsButton.Event('pdiv2_btn_ALL_OK').onClick = function () {
    var grid4 = ItsGrid.Get('grid4');
    grid4.finishEditing();
    grid4.itemsSource.forEach(function (row) {
        if (ITEM_SELECT && row.SELYN !== true) return;
        if (row.CHKVALTP === '03' && !row.CHKVALUE) row.CHKVALUE = 'OK';
    });
    grid4.refresh();
};

// 예방보전 저장 (실적키 없으면 등록, 있으면 수정, 선택 모드는 선택한 항목만, 분류 필터와 관계없이 전체 행 기준)
ItsPop.Event('pop1').onAddBtnClick = function () {
    ItsGrid.Get('grid4').finishEditing();
    var rstKey = ItsText.GetValue('pop1_txt_CHKRSTKEY');

    var maria = new ItsMaria('EQM1001_R07', rstKey ? 'SAVE_CHKRST' : 'ADD_CHKRST');
    maria.AddPanel('pdiv1');
    ItsGrid.Get('grid4').itemsSource.forEach(function (row) {
        if (ITEM_SELECT && row.SELYN !== true) return;
        maria.AddList('PLANTP_LIST', row.PLANTP);
        maria.AddList('CHKKNDCD_LIST', row.CHKKNDCD);
        maria.AddList('CHKVALUE_LIST', row.CHKVALUE);
        maria.AddList('REMARK_LIST', row.REMARK);
    });
    maria.CallProc();
    if (maria.isError) {
        maria.ShowErrMsg();
        return;
    }

    ItsPop.Close('pop1');
    SEARCH_PM(ItsGrid.GetCurrentIndex('grid1'));
    ItsMsg.Toast(rstKey ? ItsMsg.CommonMsg.SaveComplete() : ItsMsg.CommonMsg.AddComplete);
};

// 팝업 닫기
ItsPop.Event('pop1').onCancelBtnClick = function () {
    ItsPop.Close('pop1');
};
