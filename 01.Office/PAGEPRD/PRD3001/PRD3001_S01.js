/// <reference path="../../Script/reference.js" />

/* 페이지 로드 */
ItsPage.Load = function () {
    // 생산실적로트 (로트별: 실적로트 1건 = 1줄 / 품목별: 사내/외주 + 공정 + 품목 1건 = 1줄)
    ItsGrid.Create('grid1', { isCheckBoxGrid: false, isSubTotalGrid: true }, [
        column.create('사내/외주', 'GUBUN_BC', { width: 80, align: 'center', columnType: enumColumnTypes.combo, gpcd: 'PP412' }),
        column.create('생산일자', 'WORKDATE', { width: 90, align: 'center' }),
        column.create('주야구분', 'DNTPNM', { width: 70, align: 'center' }),
        column.create('실적시각', 'RSTTIME', { width: 130, align: 'center' }),
        column.create('라인', 'EQMNM', { width: 120, align: 'center' }),
        column.create('공정', 'PRCNM', { width: 100, align: 'center' }),
        column.create('외주처', 'CUSTNM', { width: 130 }),
        column.create('품목코드', 'ITEMCD', { width: 120 }),
        column.create('품명', 'ITEMNM', { width: 200 }),
        column.create('규격', 'ITEMSPEC', { width: 120 }),
        column.create('실적로트번호', 'LOTKEY', { width: 150, align: 'center' }),
        column.create('HEAT NO', 'HEATNO', { width: 120, align: 'center' }),   // 2026-12-21 원자재까지 거슬러 찾은 HEAT NO
        column.create('라벨번호', 'LABELKEY', { width: 110, align: 'center' }),
        column.create('로트수', 'LOTCNT', { width: 70, columnType: enumColumnTypes.number, decimalPrecision: 0, groupType: enumGrouping.sum }),
        column.create('양품수량', 'GOODQTY', { width: 80, columnType: enumColumnTypes.number, decimalPrecision: 0, groupType: enumGrouping.sum }),
        column.create('불량수량', 'BADQTY', { width: 80, columnType: enumColumnTypes.number, decimalPrecision: 0, groupType: enumGrouping.sum }),
        column.create('생산수량', 'PRODQTY', { width: 80, columnType: enumColumnTypes.number, decimalPrecision: 0, groupType: enumGrouping.sum }),
        column.create('현재고', 'STOCKQTY', { width: 80, columnType: enumColumnTypes.number, decimalPrecision: 0, groupType: enumGrouping.sum }),
        column.create('작업자', 'WORKEMPNM', { width: 120 }),   // 2026-12-21 실적 등록 때 작업자 (여러 명이면 쉼표)
        column.split()
    ]);

    ItsDateRange.SetInitValueFrom('dateR_WORKDATE', ItsHelper.GetYearMonth() + '-01');
    ItsCombo.SetValue('cmb_FACTORYCD', '07');   // 공장 기본값 (onChanged 로 품목 find 법인·공장도 들어감)
    ItsOnoff.SetInitValue('onoff_LOTYN', 'Y');  // 기본 로트별
};

/* 공장이 정해지면 품목 find 에 법인(REF01)·공장(REF03) 넣기. 법인코드는 공장 콤보 목록 줄의 REF01(DC_COMBO FACTORYCD) */
ItsCombo.Event('cmb_FACTORYCD').onChanged = function (value) {
    var companycd = $('#cmb_FACTORYCD').siblings('ul').children('li').filter('[data-value="' + value + '"]').attr('data-ref01');
    if (companycd == undefined || companycd == 'undefined') companycd = '';
    ItsFind.SetRef01('find_ITEMID', companycd);
    ItsFind.SetRef03('find_ITEMID', value);
};

/* 사내/외주 변경: 작업장 목록을 사내·외주처·전체 작업장으로 */
ItsCombo.Event('cmb_GUBUN_BC').onChanged = function (value) {
    var osccustcd = value == 'PP412001' ? '' : (value == 'PP412002' ? '*' : '%');
    ItsCombo.SetRef02('cmb_LINECD', osccustcd);
    ItsCombo.SetValueByIndex('cmb_LINECD', 0);
};

/* 작업장 변경: 공정·라인 목록을 작업장 기준으로 */
ItsCombo.Event('cmb_LINECD').onChanged = function (value) {
    ItsCombo.SetRef01('cmb_PRCCD', value);
    ItsCombo.SetValueByIndex('cmb_PRCCD', 0);
    ItsCombo.SetRef01('cmb_EQMCD', value);
    ItsCombo.SetRef02('cmb_EQMCD', '');
    ItsCombo.SetValueByIndex('cmb_EQMCD', 0);
};

/* 공정 변경: 라인 목록을 작업장·공정 기준으로 */
ItsCombo.Event('cmb_PRCCD').onChanged = function (value) {
    ItsCombo.SetRef02('cmb_EQMCD', value);
    ItsCombo.SetValueByIndex('cmb_EQMCD', 0);
};

/* 조회구분 변경: 그리드를 비우고 다시 조회 */
ItsOnoff.Event('onoff_LOTYN').onChanged = function (value) {
    ItsGrid.Clear('grid1');
    ItsButton.EventSearch();
};

/* 조회 */
ItsButton.EventSearch = function () {
    var maria = new ItsMaria('PRD3001_S01', 'LIST');
    maria.AddPanel('sdiv1');
    maria.CallProc();
    if (maria.isError) {
        maria.ShowErrMsg();
        return;
    }

    // 품목별이면 로트에만 있는 칸(생산일자·주야·실적시각·라인·외주처·로트번호·라벨번호)을 숨김
    var lotYn = ItsOnoff.GetValue('onoff_LOTYN') == 'Y';
    var lotFields = ['WORKDATE', 'DNTPNM', 'RSTTIME', 'EQMNM', 'CUSTNM', 'LOTKEY', 'HEATNO', 'LABELKEY', 'WORKEMPNM'];
    for (var i = 0; i < lotFields.length; i++) {
        ItsGrid.Get('grid1').columns[ItsGrid.$colIndex('grid1', lotFields[i])].visible = lotYn;
    }

    ItsGrid.SetStore('grid1', maria.store);
    ItsGrid.Get('grid1').autoSizeColumns();
    ItsMsg.Toast(ItsMsg.CommonMsg.SearchComplete(maria.store.Length()));
};
