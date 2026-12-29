/* SAL3002_R02: 영업관리 ▶ 출하삭제 */
/* 현장 TML5000_R01 [출하내역삭제] 탭과 같다: 위 = 출하번호(납품처별 묶음) 목록, 아래 = 고른 출하번호의 LOT 목록 */
/* [출하 삭제] = 출하번호 전체 삭제, [LOT 삭제] = 체크한 LOT 만 삭제. 둘 다 출고 재고 복원 + ERP 삭제 송신(프로시저 IO_SALOUT_LOT_DEL / IO_SALOUTLOT_DEL) */

/// <reference path="../../Script/reference.js" />

/* 페이지 로드 */
ItsPage.Load = function () {
    // 이번 달 1일 ~ 오늘이 기본
    ItsDateRange.SetInitValueFrom('dr_DATE', ItsHelper.GetYearMonth() + '-01');

    ItsGrid.Create('grid_SALOUT', { isCheckBoxGrid: false }, [
        column.create('출하일자', 'OUTDATE', { width: 100, align: 'center' }),
        column.create('출하번호', 'INVOICEKEY', { width: 160, align: 'center' }),
        column.create('납품처', 'CUSTNM', { width: 200 }),
        column.create('출하구분', 'OUTTPNM', { width: 90, align: 'center' }),
        column.create('출하량', 'OUTQTY', { width: 100, columnType: enumColumnTypes.number, decimalPrecision: 0 }),
        column.create('LOT수', 'LOTCNT', { width: 80, columnType: enumColumnTypes.number, decimalPrecision: 0 }),
        column.create('출하그룹키', 'GROUPKEY', { width: 160, align: 'center', hidden: true }),
        column.split()
    ]);

    ItsGrid.Create('grid_LOT', { isCheckBoxGrid: true, allowSorting: false }, [
        column.create('품목코드', 'ITEMCD', { width: 120 }),
        column.create('품명', 'ITEMNM', { width: 200 }),
        column.create('규격', 'ITEMSPEC', { width: 120 }),
        column.create('LOT NO', 'LOTKEY', { width: 150, align: 'center' }),
        column.create('출하량', 'OUTQTY', { width: 90, columnType: enumColumnTypes.number, decimalPrecision: 0 }),
        column.create('수주번호', 'SALODRKEY', { width: 120, align: 'center' }),
        column.create('수주순번', 'ODRSEQ', { width: 70, align: 'center' }),
        column.create('비고', 'REMARK', { width: 150 }),
        column.create('출하키', 'SALOUTKEY', { width: 100, hidden: true }),
        column.split()
    ]);
};

/* 조회 */
ItsButton.EventSearch = function () {
    var maria = new ItsMaria('SAL3002_R02', 'LIST_SALOUT');
    maria.AddPanel('sdiv1');
    maria.CallProc();
    if (maria.isError) {
        maria.ShowErrMsg();
        return;
    }

    ItsGrid.Clear('grid_LOT');
    ItsGrid.SetStore('grid_SALOUT', maria.store);   // 첫 줄이 선택되며 onSelect 로 LOT 목록이 채워진다
    ItsMsg.Toast(ItsMsg.CommonMsg.SearchComplete(maria.store.Length()));
};

/* 출하번호 선택 → 그 출하번호의 LOT 목록 */
ItsGrid.Event('grid_SALOUT').onSelect = function (rowIndex) {
    var maria = new ItsMaria('SAL3002_R02', 'LIST_SALOUTLOT');
    maria.AddParam('SALOUTGROUPKEY', ItsGrid.GetValue('grid_SALOUT', rowIndex, 'GROUPKEY'));
    maria.CallProc();
    if (maria.isError) {
        maria.ShowErrMsg();
        return;
    }

    ItsGrid.SetStore('grid_LOT', maria.store);
};

/* [출하 삭제] 고른 출하번호의 출하 전부 삭제 */
ItsButton.Event('btn_DEL_SALOUT').onClick = function () {
    var row = ItsGrid.GetCurrentIndex('grid_SALOUT');
    if (ItsGrid.Length('grid_SALOUT') == 0 || row < 0) {
        ItsMsg.Alert('삭제할 출하를 선택하세요.');
        return;
    }

    var invoiceKey = ItsGrid.GetValue('grid_SALOUT', row, 'INVOICEKEY');
    // 보이는 출하번호 = 거래명세서키(INVOICEKEY, 옛 출하는 빈값), 삭제는 출하그룹키(GROUPKEY) 기준
    ItsMsg.Confirm('출하번호 ' + invoiceKey + ' 의 출하를 삭제합니다.\n출고한 재고가 다시 복원됩니다.\n삭제하시겠습니까?', function () {
        var maria = new ItsMaria('SAL3002_R02', 'DEL_SALOUT');
        maria.AddParam('SALOUTGROUPKEY', ItsGrid.GetValue('grid_SALOUT', row, 'GROUPKEY'));
        maria.CallProc();
        if (maria.isError) {
            maria.ShowErrMsg();
            return;
        }

        ItsMsg.Toast('정상적으로 삭제 되었습니다.');
        ItsButton.EventSearch();
    });
};

/* [LOT 삭제] 아래 LOT 목록에서 체크한 LOT 만 삭제 */
ItsButton.Event('btn_DEL_SALOUTLOT').onClick = function () {
    var row = ItsGrid.GetCurrentIndex('grid_SALOUT');
    if (ItsGrid.Length('grid_SALOUT') == 0 || row < 0) {
        ItsMsg.Alert('삭제할 출하를 선택하세요.');
        return;
    }

    var lotCnt = 0;
    var lotQty = 0;
    for (var i = 0; i < ItsGrid.Length('grid_LOT'); i++) {
        if (ItsGrid.IsChecked('grid_LOT', i)) {
            lotCnt++;
            lotQty += Number(ItsGrid.GetValue('grid_LOT', i, 'OUTQTY'));
        }
    }
    if (lotCnt == 0) {
        ItsMsg.Alert('삭제할 LOT 를 체크하세요.');
        return;
    }

    var invoiceKey = ItsGrid.GetValue('grid_SALOUT', row, 'INVOICEKEY');
    ItsMsg.Confirm('출하번호 ' + invoiceKey + ' 의 LOT ' + lotCnt + '개, 총 ' + lotQty.toLocaleString() + ' 을(를) 삭제합니다.\n출고한 재고가 다시 복원됩니다.\n삭제하시겠습니까?', function () {
        var maria = new ItsMaria('SAL3002_R02', 'DEL_SALOUTLOT');
        maria.AddParam('SALOUTGROUPKEY', ItsGrid.GetValue('grid_SALOUT', row, 'GROUPKEY'));
        for (var i = 0; i < ItsGrid.Length('grid_LOT'); i++) {
            if (ItsGrid.IsChecked('grid_LOT', i)) {
                maria.AddList('LOTKEY_LIST', ItsGrid.GetValue('grid_LOT', i, 'LOTKEY'));
            }
        }
        maria.CallProc();
        if (maria.isError) {
            maria.ShowErrMsg();
            return;
        }

        ItsMsg.Toast('정상적으로 삭제 되었습니다.');
        ItsButton.EventSearch();   // 출하량·LOT수 다시 조회 (LOT 가 다 지워진 출하번호는 목록에서 빠짐)
    });
};