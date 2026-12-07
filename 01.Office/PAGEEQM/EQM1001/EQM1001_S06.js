/// <reference path="../../Script/reference.js" />

// 페이지 로드
ItsPage.Load = function () {
    ItsGrid.Create('grid_MONTH', { isCheckBoxGrid: false, isSubTotalGrid: false }, [
        column.create('월', 'MMNM', { width: 70, align: 'center' }),
        column.create('월번호', 'MM', { hidden: true }),
        column.create('계획', 'PLANCNT', { width: 70, columnType: enumColumnTypes.number, decimalPrecision: 0 }),
        column.create('완료', 'DONECNT', { width: 70, columnType: enumColumnTypes.number, decimalPrecision: 0 }),
        column.create('미완료', 'UNDONECNT', { width: 70, columnType: enumColumnTypes.number, decimalPrecision: 0 }),
        column.create('완료율', 'DONERATE', { width: 70, align: 'center' }),
        column.split()
    ]);

    ItsGrid.Create('grid_LINE', { isCheckBoxGrid: false, isSubTotalGrid: false }, [
        column.create('작업장', 'LINECD', { width: 80, align: 'center', columnType: enumColumnTypes.combo, gpcd: 'LINECD', readOnly: true }),
        column.create('공정', 'EQMTP', { width: 80, align: 'center', columnType: enumColumnTypes.combo, gpcd: 'FM100', readOnly: true }),
        column.create('라인', 'EQMGROUP1', { width: 80, align: 'center', columnType: enumColumnTypes.combo, gpcd: 'FM113', readOnly: true }),
        column.create('라인명', 'EQMGROUP1NM', { hidden: true }),
        column.create('계획', 'PLANCNT', { width: 70, columnType: enumColumnTypes.number, decimalPrecision: 0 }),
        column.create('완료', 'DONECNT', { width: 70, columnType: enumColumnTypes.number, decimalPrecision: 0 }),
        column.create('미완료', 'UNDONECNT', { width: 70, columnType: enumColumnTypes.number, decimalPrecision: 0 }),
        column.create('완료율', 'DONERATE', { width: 70, align: 'center' }),
        column.split()
    ]);

    ItsGrid.Create('grid_EQM', { isCheckBoxGrid: false, isSubTotalGrid: false }, [
        column.create('설비코드', 'EQMCD', { width: 100, align: 'center' }),
        column.create('설비명', 'EQMNM', { width: 200 }),
        column.create('등급', 'EQMGRADENM', { width: 70, align: 'center' }),
        column.create('계획점검자', 'PLANEMPNM', { width: 90, align: 'center' }),
        column.create('계획일', 'PLANDATE', { width: 100, align: 'center' }),
        column.create('점검일', 'CHKDATE', { width: 100, align: 'center' }),
        column.create('실적점검자', 'RSTEMPNM', { width: 90, align: 'center' }),
        column.create('상태', 'STATUSNM', { width: 70, align: 'center' }),
        column.split()
    ]);

    // 완료 녹색·미완료 적색 글자 표시
    SetDoneColor('grid_MONTH');
    SetDoneColor('grid_LINE');
    SetDoneColor('grid_EQM');

    ItsCombo.SetValueByIndex('cmb_SYEAR', 4);
};

// 완료 대수·완료 상태는 녹색, 미완료 대수(1 이상)·미완료 상태는 적색, 합계 행은 굵게
function SetDoneColor(gridId) {
    ItsGrid.Get(gridId).formatItem.addHandler(function (s, e) {
        if (e.panel != s.cells) return;

        var field = s.columns[e.col].binding || '';
        var val = (ItsGrid.GetValue(gridId, e.row, field) || '').toString();
        var color = '';
        if (field == 'DONECNT' || val == '완료') {
            color = '#2E7D32';
        } else if ((field == 'UNDONECNT' && Number(val) > 0) || val == '미완료') {
            color = 'red';
        }
        e.cell.style.color = color;
        e.cell.style.fontWeight = gridId == 'grid_MONTH' && ItsGrid.GetValue(gridId, e.row, 'MMNM') == '합계' ? 'bold' : '';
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

// 월별 계획·완료 대수 조회
ItsButton.EventSearch = function () {
    ItsGrid.Clear('grid_LINE');
    ItsGrid.Clear('grid_EQM');
    ItsLabel.SetText('lbl_LINE', '■ 라인별');
    ItsLabel.SetText('lbl_EQM', '■ 설비 목록');

    var maria = new ItsMaria('EQM1001_S06', 'LIST_MONTH');
    maria.AddPanel('sdiv1');
    maria.CallProc();
    if (maria.isError) {
        maria.ShowErrMsg();
        return;
    }

    ItsGrid.SetStore('grid_MONTH', maria.store);
    ItsMsg.Toast(ItsMsg.CommonMsg.SearchComplete(maria.store.Length()));
};

// 선택 월(합계는 연간)의 라인별 계획·완료 대수 조회
ItsGrid.Event('grid_MONTH').onSelect = function () {
    var rowIndex = ItsGrid.GetCurrentIndex('grid_MONTH');

    ItsGrid.Clear('grid_EQM');
    ItsLabel.SetText('lbl_EQM', '■ 설비 목록');
    ItsLabel.SetText('lbl_LINE', '■ ' + ItsGrid.GetValue('grid_MONTH', rowIndex, 'MMNM') + ' 라인별');

    var maria = new ItsMaria('EQM1001_S06', 'LIST_LINE');
    maria.AddPanel('sdiv1');
    maria.AddParam('MM', ItsGrid.GetValue('grid_MONTH', rowIndex, 'MM'));
    maria.CallProc();
    if (maria.isError) {
        maria.ShowErrMsg();
        return;
    }

    ItsGrid.SetStore('grid_LINE', maria.store);
};

// 선택 월·라인의 설비 목록 조회
ItsGrid.Event('grid_LINE').onSelect = function () {
    var monthIndex = ItsGrid.GetCurrentIndex('grid_MONTH');
    var rowIndex = ItsGrid.GetCurrentIndex('grid_LINE');

    ItsLabel.SetText('lbl_EQM', '■ ' + ItsGrid.GetValue('grid_MONTH', monthIndex, 'MMNM') + ' ' + ItsGrid.GetValue('grid_LINE', rowIndex, 'EQMGROUP1NM') + ' 설비 목록');

    var maria = new ItsMaria('EQM1001_S06', 'LIST_EQM');
    maria.AddPanel('sdiv1');
    maria.AddParam('MM', ItsGrid.GetValue('grid_MONTH', monthIndex, 'MM'));
    maria.AddParam('SEL_LINECD', ItsGrid.GetValue('grid_LINE', rowIndex, 'LINECD'));
    maria.AddParam('SEL_EQMTP', ItsGrid.GetValue('grid_LINE', rowIndex, 'EQMTP'));
    maria.AddParam('SEL_EQMGROUP1', ItsGrid.GetValue('grid_LINE', rowIndex, 'EQMGROUP1'));
    maria.CallProc();
    if (maria.isError) {
        maria.ShowErrMsg();
        return;
    }

    ItsGrid.SetStore('grid_EQM', maria.store);
};
