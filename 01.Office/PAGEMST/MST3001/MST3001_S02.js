/// <reference path="../../Script/reference.js" />

/* MST3001_S02: 외주처 소모품 불출이력 조회 (현장 TML1030_R02 불출 → TML1030_R03 수령 → MST3001_R06 수령확정 의 이력을 소모품 단위로 한 번에) */

ItsPage.Load = function () {
    ItsGrid.Create('grid1', {}, [
        column.create("상태", "STATUSNM", { width: 70, align: 'center' }),
        column.create("불출일자", "RELEASEDATE", { width: 90, align: 'center' }),
        column.create("불출라인", "EQMNM", { width: 140 }),
        column.create("소모품코드", "ITEMCD", { width: 120, align: 'center' }),
        column.create("소모품명", "ITEMNM", { width: 160 }),
        column.create("규격", "ITEMSPEC", { width: 160 }),
        column.create("불출수량", "RELQTY", { width: 80, align: 'right', format: '#,##0' }),
        column.create("수령수량", "RECQTY", { width: 80, align: 'right', format: '#,##0' }),
        column.create("불출자", "EMPNM_RELEASE", { width: 80, align: 'center' }),
        column.create("수령자", "EMPNM_RECIEVE", { width: 80, align: 'center' }),
        column.create("수령일자", "RECIEVEDATE", { width: 90, align: 'center' }),
        column.create("확정자", "EMPNM_CONFIRM", { width: 80, align: 'center' }),
        column.create("확정일자", "CONFIRMDATE", { width: 90, align: 'center' }),
        column.create("불출증키", "RELEASEKEY", { width: 120, align: 'center' }),
    ]);
};

/* 조회 (불출일자, 라인) */
ItsButton.EventSearch = function () {
    var maria = new ItsMaria('MST3001_S02', 'SEL_HISTORY');
    maria.AddPanel('sdiv1');
    maria.CallProc();
    if (maria.isError) {
        maria.ShowErrMsg();
        return;
    }

    ItsGrid.SetStore('grid1', maria.store);
    ItsMsg.Toast(ItsMsg.CommonMsg.SearchComplete(maria.store.Length()));
};
