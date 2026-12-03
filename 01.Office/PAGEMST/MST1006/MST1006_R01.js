/// <reference path="../../Script/reference.js" />

/* 페이지 로드 시 수행 */
ItsPage.Load = function () {
    // 라인별 목표 그리드
    ItsGrid.Create('grid1', { isCheckBoxGrid: true }, [
        column.create('작업장', 'LINECD', { width: 90, align: 'center', columnType: enumColumnTypes.combo, gpcd: 'LINECD' }),
        column.create('공정', 'EQMTP', { width: 80, align: 'center', columnType: enumColumnTypes.combo, gpcd: 'FM100' }),
        column.create('라인', 'EQMGROUP1', { width: 70, align: 'center', columnType: enumColumnTypes.combo, gpcd: 'FM113' }),
        column.create('목표 점유율(%)', 'GOALRATE', { width: 110, columnType: enumColumnTypes.number, decimalPrecision: 2, readOnly: false }),
        column.create('년 목표 비가동시간(hr)', 'GOALHR', { width: 150, columnType: enumColumnTypes.number, decimalPrecision: 0, readOnly: false }),
        column.split()
    ]);

    // 선택 라인의 설비별 목표 그리드
    ItsGrid.Create('grid2', { isCheckBoxGrid: true }, [
        column.create('설비코드', 'FANO', { width: 100, align: 'center' }),
        column.create('설비명', 'EQMNM', { width: 200 }),
        column.create('목표 점유율(%)', 'GOALRATE', { width: 110, columnType: enumColumnTypes.number, decimalPrecision: 2, readOnly: false }),
        column.split()
    ]);

    // 라인 일괄등록 대상 그리드
    ItsGrid.Create('grid_LINE_BATCH', { isCheckBoxGrid: true }, [
        column.create('작업장', 'LINECD', { width: 90, align: 'center', columnType: enumColumnTypes.combo, gpcd: 'LINECD' }),
        column.create('공정', 'EQMTP', { width: 80, align: 'center', columnType: enumColumnTypes.combo, gpcd: 'FM100' }),
        column.create('라인', 'EQMGROUP1', { width: 70, align: 'center', columnType: enumColumnTypes.combo, gpcd: 'FM113' }),
        column.create('목표 점유율(%)', 'GOALRATE', { width: 110, columnType: enumColumnTypes.number, decimalPrecision: 2 }),
        column.create('년 목표 비가동시간(hr)', 'GOALHR', { width: 150, columnType: enumColumnTypes.number, decimalPrecision: 0 }),
        column.split()
    ]);

    // 설비 일괄등록 대상 그리드
    ItsGrid.Create('grid_EQM_BATCH', { isCheckBoxGrid: true }, [
        column.create('작업장', 'LINECD', { width: 90, align: 'center', columnType: enumColumnTypes.combo, gpcd: 'LINECD' }),
        column.create('공정', 'EQMTP', { width: 80, align: 'center', columnType: enumColumnTypes.combo, gpcd: 'FM100' }),
        column.create('라인', 'EQMGROUP1', { width: 70, align: 'center', columnType: enumColumnTypes.combo, gpcd: 'FM113' }),
        column.create('설비코드', 'FANO', { width: 100, align: 'center' }),
        column.create('설비명', 'EQMNM', { width: 200 }),
        column.create('목표 점유율(%)', 'GOALRATE', { width: 110, columnType: enumColumnTypes.number, decimalPrecision: 2 }),
        column.split()
    ]);

    SET_BATCH_VIEW('grid_LINE_BATCH', 'lbl_LINE_BATCH_CNT', 'lbl_LINE_BATCH_TOT');
    SET_BATCH_VIEW('grid_EQM_BATCH', 'lbl_EQM_BATCH_CNT', 'lbl_EQM_BATCH_TOT');

    ItsCombo.SetValueByIndex('cmb_SYEAR', 4);
};

// 일괄등록 대상 그리드: 체크 해제한 행은 흐린 글씨, 화면이 바뀔 때마다 적용 대상 수 갱신
function SET_BATCH_VIEW(gridId, cntId, totId) {
    var grid = ItsGrid.Get(gridId);

    grid.formatItem.addHandler(function (s, e) {
        if (e.panel != s.cells || ItsGrid.IsChecked(gridId, e.row)) return;
        e.cell.style.color = '#AAAAAA';
    });

    grid.updatedView.addHandler(function () {
        var cnt = 0;
        for (var i = 0; i < ItsGrid.Length(gridId); i++) {
            if (ItsGrid.IsChecked(gridId, i)) cnt++;
        }
        $('#' + cntId).text(cnt);
        $('#' + totId).text(ItsGrid.Length(gridId));
    });
}

// 목표년도 라인별 목표 조회
ItsButton.EventSearch = function () {
    ItsGrid.Clear('grid2');

    var maria = new ItsMaria('MST1006_R01', 'LIST_LINE');
    maria.AddPanel('sdiv1');
    maria.CallProc();
    if (maria.isError) {
        maria.ShowErrMsg();
        return;
    }

    ItsGrid.SetStore('grid1', maria.store);
    ItsMsg.Toast(ItsMsg.CommonMsg.SearchComplete(maria.store.Length()));
};

// 라인 선택시 해당 라인의 설비별 목표 조회
ItsGrid.Event('grid1').onSelect = function () {
    ItsGrid.Clear('grid2');

    var row = ItsGrid.GetCurrentIndex('grid1');
    var maria = new ItsMaria('MST1006_R01', 'LIST_EQM');
    maria.AddParam('SYEAR', ItsGrid.GetValue('grid1', row, 'SYEAR'));
    maria.AddParam('LINECD', ItsGrid.GetValue('grid1', row, 'LINECD'));
    maria.AddParam('EQMTP', ItsGrid.GetValue('grid1', row, 'EQMTP'));
    maria.AddParam('EQMGROUP1', ItsGrid.GetValue('grid1', row, 'EQMGROUP1'));
    maria.CallProc();
    if (maria.isError) {
        maria.ShowErrMsg();
        return;
    }

    ItsGrid.SetStore('grid2', maria.store);
};

// 체크한 라인·설비 목표 저장 (라인은 목표 점유율·년 목표 비가동시간을 둘 다, 설비는 목표 점유율을 비우면 목표 삭제)
ItsButton.EventSave = function () {
    var lineRows = [], eqmRows = [];
    for (var i = 0; i < ItsGrid.Length('grid1'); i++) {
        if (ItsGrid.IsChecked('grid1', i)) lineRows.push(i);
    }
    for (var j = 0; j < ItsGrid.Length('grid2'); j++) {
        if (ItsGrid.IsChecked('grid2', j)) eqmRows.push(j);
    }
    if (lineRows.length + eqmRows.length == 0) {
        ItsMsg.Alert('저장할 행을 체크하세요.');
        return;
    }

    ItsMsg.Confirm('선택하신 항목을 저장하시겠습니까?', function () {
        var cnt = 0;
        for (var a = 0; a < lineRows.length; a++) {
            if (!SAVE_GOAL('grid1', 'SAVE_LINE', lineRows[a])) return;
            cnt++;
        }
        for (var b = 0; b < eqmRows.length; b++) {
            if (!SAVE_GOAL('grid2', 'SAVE_EQM', eqmRows[b])) return;
            cnt++;
        }

        ItsMsg.Toast(ItsMsg.CommonMsg.SaveComplete(cnt));
        ItsButton.EventSearch();
    });
};

// 그리드 한 행의 목표 저장
function SAVE_GOAL(gridId, callType, index) {
    var maria = new ItsMaria('MST1006_R01', callType);
    maria.AddRecord(gridId, index);
    maria.CallProc();
    if (maria.isError) {
        maria.ShowErrMsg();
        return false;
    }
    return true;
}

// 라인 일괄등록 팝업 열기 (조회된 라인 전체를 체크한 상태로 표시)
ItsButton.Event('btn_OPEN_LINE_BATCH').onClick = function () {
    if (ItsGrid.Length('grid1') == 0) {
        ItsMsg.Alert('라인별 목표를 먼저 조회하세요.');
        return;
    }

    var data = [];
    for (var i = 0; i < ItsGrid.Length('grid1'); i++) {
        data.push(ItsGrid.GetRowData('grid1', i));
    }

    ItsText.SetValue('txt_LINE_BATCH_GOALRATE', '', false);
    ItsText.SetValue('txt_LINE_BATCH_GOALHR', '', false);
    ItsGrid.Clear('grid_LINE_BATCH');
    ItsPop.Open('pop_LINE_BATCH');
    SET_BATCH_STORE('grid_LINE_BATCH', data);
};

// 설비 일괄등록 팝업 열기 (조회된 라인 전체의 설비를 체크한 상태로 표시)
ItsButton.Event('btn_OPEN_EQM_BATCH').onClick = function () {
    if (ItsGrid.Length('grid1') == 0) {
        ItsMsg.Alert('라인별 목표를 먼저 조회하세요.');
        return;
    }

    var maria = new ItsMaria('MST1006_R01', 'LIST_EQM_BATCH');
    maria.AddParam('SYEAR', ItsGrid.GetValue('grid1', 0, 'SYEAR'));
    for (var i = 0; i < ItsGrid.Length('grid1'); i++) {
        maria.AddList('KEY_LIST', GET_LINE_KEY('grid1', i));
    }
    maria.CallProc();
    if (maria.isError) {
        maria.ShowErrMsg();
        return;
    }

    ItsText.SetValue('txt_EQM_BATCH_GOALRATE', '', false);
    ItsGrid.Clear('grid_EQM_BATCH');
    ItsPop.Open('pop_EQM_BATCH');
    SET_BATCH_STORE('grid_EQM_BATCH', maria.store.data);
};

// 일괄등록 대상 그리드에 목록을 전체 체크해서 표시
function SET_BATCH_STORE(gridId, data) {
    for (var i = 0; i < data.length; i++) {
        data[i].isRowCheck = true;
    }
    ItsGrid.SetStore(gridId, { data: data });
    ItsGrid.CheckAll(gridId);
}

// 라인 키 (작업장|공정|라인)
function GET_LINE_KEY(gridId, index) {
    return ItsGrid.GetValue(gridId, index, 'LINECD') + '|' + ItsGrid.GetValue(gridId, index, 'EQMTP') + '|' + ItsGrid.GetValue(gridId, index, 'EQMGROUP1');
}

// 체크한 라인에 목표 일괄등록 (비운 항목은 기존 값 유지)
ItsButton.Event('btn_SAVE_LINE_BATCH').onClick = function () {
    var maria = new ItsMaria('MST1006_R01', 'BATCH_LINE');
    maria.AddParam('SYEAR', ItsGrid.GetValue('grid1', 0, 'SYEAR'));
    maria.AddParam('GOALRATE', ItsText.GetValue('txt_LINE_BATCH_GOALRATE'));
    maria.AddParam('GOALHR', ItsText.GetValue('txt_LINE_BATCH_GOALHR'));
    var cnt = 0;
    for (var i = 0; i < ItsGrid.Length('grid_LINE_BATCH'); i++) {
        if (!ItsGrid.IsChecked('grid_LINE_BATCH', i)) continue;
        maria.AddList('KEY_LIST', GET_LINE_KEY('grid_LINE_BATCH', i));
        cnt++;
    }

    SAVE_BATCH(maria, 'pop_LINE_BATCH', cnt);
};

// 체크한 설비에 목표 점유율 일괄등록
ItsButton.Event('btn_SAVE_EQM_BATCH').onClick = function () {
    var maria = new ItsMaria('MST1006_R01', 'BATCH_EQM');
    maria.AddParam('SYEAR', ItsGrid.GetValue('grid1', 0, 'SYEAR'));
    maria.AddParam('GOALRATE', ItsText.GetValue('txt_EQM_BATCH_GOALRATE'));
    var cnt = 0;
    for (var i = 0; i < ItsGrid.Length('grid_EQM_BATCH'); i++) {
        if (!ItsGrid.IsChecked('grid_EQM_BATCH', i)) continue;
        maria.AddList('KEY_LIST', ItsGrid.GetValue('grid_EQM_BATCH', i, 'FANO'));
        cnt++;
    }

    SAVE_BATCH(maria, 'pop_EQM_BATCH', cnt);
};

// 일괄등록 저장 후 팝업 닫고 재조회
function SAVE_BATCH(maria, popId, cnt) {
    if (cnt == 0) {
        ItsMsg.Alert('일괄등록할 대상을 체크하세요.');
        return;
    }

    ItsMsg.Confirm('선택하신 항목을 저장하시겠습니까?', function () {
        maria.CallProc();
        if (maria.isError) {
            maria.ShowErrMsg();
            return;
        }

        ItsPop.Close(popId);
        ItsMsg.Toast(ItsMsg.CommonMsg.SaveComplete(cnt));
        ItsButton.EventSearch();
    });
}

// 일괄등록 팝업 닫기
ItsButton.Event('btn_CLOSE_LINE_BATCH').onClick = function () {
    ItsPop.Close('pop_LINE_BATCH');
};

ItsButton.Event('btn_CLOSE_EQM_BATCH').onClick = function () {
    ItsPop.Close('pop_EQM_BATCH');
};

// 작업장 변경시 공정·라인 콤보를 그 작업장 기준으로 변경
ItsCombo.Event('cmb_LINECD').onChanged = function () {
    ItsCombo.SetRef01('cmb_EQMTP', ItsCombo.GetValue('cmb_LINECD'));
    ItsCombo.SetValue('cmb_EQMTP', '', false);

    ItsCombo.SetRef01('cmb_EQMGROUP1', ItsCombo.GetValue('cmb_LINECD'), false);
    ItsCombo.SetRef02('cmb_EQMGROUP1', '');
    ItsCombo.SetValue('cmb_EQMGROUP1', '', false);
};

// 공정 변경시 라인 콤보를 그 공정 기준으로 변경
ItsCombo.Event('cmb_EQMTP').onChanged = function () {
    ItsCombo.SetRef02('cmb_EQMGROUP1', ItsCombo.GetValue('cmb_EQMTP'));
    ItsCombo.SetValue('cmb_EQMGROUP1', '', false);
};
