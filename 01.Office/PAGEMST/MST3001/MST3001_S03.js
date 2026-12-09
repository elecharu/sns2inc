/// <reference path="../../Script/reference.js" />

/* 페이지 로드 시 수행 */
ItsPage.Load = function () {
    // 2026-12-09 [일자별 사용부품] 출고일자·품목별 출고 집계 그리드 (행마다 출고일자 표시, 품목유형 표시)
    ItsGrid.Create('grid1', { isCheckBoxGrid: false }, [
        column.create('품목ID', 'ITEMID', { width: 100, hidden: true }),
        column.create('출고일자', 'INOUTDATE', { width: 90, align: 'center' }),
        column.create('품목유형', 'ITEMCG', { width: 80, align: 'center', columnType: enumColumnTypes.combo, gpcd: 'DM100' }),
        column.create('품목코드', 'ITEMCD', { width: 110, align: 'center' }),
        column.create('품명', 'ITEMNM', { width: 160 }),
        column.create('규격', 'ITEMSPEC', { width: 130 }),
        column.create('단위', 'ITEMUNIT', { width: 50, align: 'center', columnType: enumColumnTypes.combo, gpcd: 'DM150' }),
        column.create('출고건수', 'OUTCNT', { width: 70, align: 'right', columnType: enumColumnTypes.number, decimalPrecision: 0 }),
        column.create('출고수량', 'OUTQTY', { width: 80, align: 'right', columnType: enumColumnTypes.number }),
        column.split()
    ]);

    // 2026-12-09 [사용처] 선택 일자·품목의 출고 건별 사용처 그리드 (수량 합계 행, 설비 작업장·공정, 공무작업일지 연결 출고의 고장유형·고장부위)
    ItsGrid.Create('grid2', { isCheckBoxGrid: false, isSubTotalGrid: true }, [
        column.create('작업장', 'LINECD', { width: 90, align: 'center', columnType: enumColumnTypes.combo, gpcd: 'LINECD' }),
        column.create('공정', 'EQMTP', { width: 80, align: 'center', columnType: enumColumnTypes.combo, gpcd: 'FM100' }),
        column.create('라인', 'EQMGROUP1NM', { width: 70, align: 'center' }),
        column.create('설비코드', 'EQMCD', { width: 90, align: 'center' }),
        column.create('설비명', 'EQMNM', { width: 150 }),
        column.create('수량', 'OUTQTY', { width: 80, align: 'right', columnType: enumColumnTypes.number, groupType: enumGrouping.sum }),
        column.create('출고자', 'EMPNM', { width: 80, align: 'center' }),
        column.create('고장유형', 'FAILTP', { width: 90, align: 'center', columnType: enumColumnTypes.combo, gpcd: 'FM307' }),
        column.create('고장부위', 'FAILPART', { width: 110, align: 'center', columnType: enumColumnTypes.combo, gpcd: 'FM303' }),
        column.split()
    ]);

    // 2026-12-09 품목유형 조회조건 (설비부품 정보조회 MST3001_R03과 같은 목록, 공통코드 DM100 중 설비부품 유형만)
    ItsCombo.SetListByArr('cmb_ITEMCG', ['전체', '설비자재', '소모자재', '준공구'], ['*', 'DM100700', 'DM100750', 'DM100760']);
    ItsCombo.SetValue('cmb_ITEMCG', '*');

    // 2026-12-09 출고일자 기본값 1주일, 페이지 접속시 조회
    ItsDateRange.SetInitValueFrom('date_SEARCH', ItsHelper.AddDay(-7, ItsHelper.GetYearMonthDay()));
    ItsButton.EventSearch();
};

// 2026-12-09 [조회] 출고일자 기간·품목의 일자별 사용부품 조회
ItsButton.EventSearch = function () {
    ItsGrid.Clear('grid2');

    var maria = new ItsMaria('MST3001_S03', 'LIST_DAY');
    maria.AddPanel('sdiv1');
    maria.CallProc();
    if (maria.isError) {
        maria.ShowErrMsg();
        return;
    }

    ItsGrid.SetStore('grid1', maria.store);
    ItsMsg.Toast(ItsMsg.CommonMsg.SearchComplete(maria.store.Length()));
};

// 2026-12-09 [일자별 사용부품 그리드] 선택시 그 날 그 부품의 사용처 조회
ItsGrid.Event('grid1').onSelect = function () {
    ItsGrid.Clear('grid2');

    var row = ItsGrid.GetCurrentIndex('grid1');
    var maria = new ItsMaria('MST3001_S03', 'LIST_USE');
    maria.AddParam('OUTDATE', ItsGrid.GetValue('grid1', row, 'INOUTDATE'));
    maria.AddParam('ITEMID', ItsGrid.GetValue('grid1', row, 'ITEMID'));
    maria.CallProc();
    if (maria.isError) {
        maria.ShowErrMsg();
        return;
    }

    ItsGrid.SetStore('grid2', maria.store);
};
