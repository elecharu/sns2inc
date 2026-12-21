/// <reference path="../../Script/reference.js" />

/* 2026-12-21 김영철 1공장 MES 자재이동조회(MTR5002_S02)를 2공장 구조로 이식
   - 이동유형은 출고유형(COMOUT.OUTTP = 공통코드 INTP)으로 구분, 중량·B LOT·타각번호 항목은 2공장에 없어서 제외 */

/* 페이지 로드 시 수행 */
ItsPage.Load = function () {

    /* 그리드 생성 */
    ItsGrid.Create('grid1', { isSubTotalGrid: true }, [
        column.create("이동일자", "OUTDATE", { width: 100, align: 'center' }),
        column.create("품목코드", "ITEMCD", { width: 120, align: 'center' }),
        column.create("품명", "ITEMNM", { width: 200 }),
        column.create("규격", "ITEMSPEC", { width: 130 }),
        column.create("관리번호", "EONO", { width: 100 }),
        column.create("유형", "ITEMCG", { width: 80, align: 'center', columnType: enumColumnTypes.combo, gpcd: 'DM100' }),
        column.create("출고창고", "OUTWARE", { width: 110, align: 'center' }),
        column.create("입고창고", "INWARE", { width: 110, align: 'center' }),
        column.create("이동유형", "MOVETP", { width: 150, align: 'center', columnType: enumColumnTypes.combo, gpcd: 'INTP' }),
        column.create("수량", "MOVEQTY", { width: 80, columnType: enumColumnTypes.number, groupType: enumGrouping.sum }),
        column.create("작업자", "EMPNM", { width: 80, align: 'center' }),
        column.create("이동키", "GROUPKEY", { hidden: true }),
        column.create("품목ID", "ITEMID", { hidden: true }),
        column.create("출고창고코드", "OUTWARECD", { hidden: true }),
        column.split()
    ]);

    ItsGrid.Create('grid2', { isSubTotalGrid: true }, [
        column.create("LOT NO", "LOTKEY", { width: 120, align: 'center' }),
        column.create("품명", "ITEMNM", { width: 200 }),
        column.create("관리번호", "EONO", { width: 100 }),
        column.create("규격", "ITEMSPEC", { width: 130 }),
        column.create("HEAT NO", "HEATNO", { width: 110, align: 'center' }),
        column.create("수량", "OUTQTY", { width: 80, columnType: enumColumnTypes.number, groupType: enumGrouping.sum }),
        column.create("출고부서", "DEPTCD", { width: 100, align: 'center' }),
        column.create("등록자", "EMPCD", { width: 100, align: 'center' }),
        column.create("등록일", "RTIME", { width: 150, align: 'center' }),
        column.create("비고", "REMARK", { width: 100 }),
        column.split()
    ]);

    ItsGrid.Create('grid3', { isSubTotalGrid: true }, [
        column.create("이동일자", "OUTDATE", { width: 100, align: 'center' }),
        column.create("품목코드", "ITEMCD", { width: 120, align: 'center' }),
        column.create("품명", "ITEMNM", { width: 200 }),
        column.create("규격", "ITEMSPEC", { width: 130 }),
        column.create("관리번호", "EONO", { width: 100 }),
        column.create("유형", "ITEMCG", { width: 80, align: 'center', columnType: enumColumnTypes.combo, gpcd: 'DM100' }),
        column.create("출고창고", "OUTWARE", { width: 110, align: 'center' }),
        column.create("입고창고", "INWARE", { width: 110, align: 'center' }),
        column.create("이동유형", "MOVETP", { width: 150, align: 'center', columnType: enumColumnTypes.combo, gpcd: 'INTP' }),
        column.create("LOT NO", "LOTKEY", { width: 120, align: 'center' }),
        column.create("HEAT NO", "HEATNO", { width: 110, align: 'center' }),
        column.create("수량", "OUTQTY", { width: 80, columnType: enumColumnTypes.number, groupType: enumGrouping.sum }),
        column.create("작업자", "EMPNM", { width: 80, align: 'center' }),
        column.create("등록일시", "RTIME", { width: 150, align: 'center' }),
        column.split()
    ]);

    ItsDateRange.SetInitValueFrom('dr_DATE', ItsHelper.AddDay(-7, ItsHelper.GetYearMonthDay()));
    ItsCombo.SetValue('sdiv1_combo_FACTORYCD', '07', true);   // 공장 기본값 (onChanged 로 품목 찾기의 법인·공장도 들어감)
};

var _tabstate = 0;

/* TAB 변경 EVENT */
ItsTab.Event('tab1').onTabChanged = function (newPanel) {
    _tabstate = newPanel;
}

/* 조회 */
ItsButton.EventSearch = function () {

    switch (_tabstate) {

        case 0:

            ItsGrid.Clear('grid2');
            var maria = new ItsMaria('MTR5002_S02', 'LIST_COMOUT');
            maria.AddPanel('sdiv1');
            maria.CallProc();
            if (maria.isError) {
                maria.ShowErrMsg();
                return;
            }

            ItsGrid.SetStore('grid1', maria.store);
            ItsGrid.SelectRow('grid1', 0);
            ItsMsg.Toast(ItsMsg.CommonMsg.SearchComplete(maria.store.data.length));
            ItsGrid.Get('grid1').autoSizeColumns();
            break;

        case 1:

            var maria = new ItsMaria('MTR5002_S02', 'LIST_COMOUT_LOT');
            maria.AddPanel('sdiv1');
            maria.CallProc();
            if (maria.isError) {
                maria.ShowErrMsg();
                return;
            }

            ItsGrid.SetStore('grid3', maria.store);
            ItsMsg.Toast(ItsMsg.CommonMsg.SearchComplete(maria.store.data.length));
            ItsGrid.Get('grid3').autoSizeColumns();
            break;

    }
};

/* 왼쪽 이동 한 줄을 고르면 그 이동의 로트 목록 */
ItsGrid.Event('grid1').onSelect = function (rowIndex, field) {
    var maria = new ItsMaria('MTR5002_S02', 'LIST_COMOUTLOT');
    maria.AddRecord('grid1', rowIndex);
    maria.CallProc();
    if (maria.isError) {
        maria.ShowErrMsg();
        return;
    }

    if (maria.store.data.length > 0) {
        ItsGrid.SetStore('grid2', maria.store);
        ItsGrid.Get('grid2').autoSizeColumns();
    }
};

ItsText.Event('txt_LOTKEY').onKeyEnter = function () {
    ItsButton.EventSearch();
}

ItsText.Event('sdiv1_text_HEATNO').onKeyEnter = function () {
    ItsButton.EventSearch();
}

ItsText.Event('sdiv1_text_KEYWORD').onKeyEnter = function () {
    ItsButton.EventSearch();
}

/* 공장이 정해지면 품목 find 에 법인(REF01)·공장(REF03) 넣기. 법인코드는 공장 콤보 목록 줄의 REF01(DC_COMBO FACTORYCD) */
ItsCombo.Event('sdiv1_combo_FACTORYCD').onChanged = function (value) {
    var companycd = $('#sdiv1_combo_FACTORYCD').siblings('ul').children('li').filter('[data-value="' + value + '"]').attr('data-ref01');
    if (companycd == undefined || companycd == 'undefined') companycd = '';
    ItsFind.SetRef01('sdiv1_find_ITEMID', companycd);
    ItsFind.SetRef03('sdiv1_find_ITEMID', value);
}