/// <reference path="../../Script/reference.js" />


ItsPage.Load = function () {

    // 현재고 (창고·품목별)
    ItsGrid.Create('grid1', { isSubTotalGrid: true }, [
        column.create('창고코드', 'WARECD', { width: 100, hidden: true }),
        column.create('창고명', 'WARENM', { width: 100, align: 'center' }),
        column.create('품목ID', 'ITEMID', { hidden: true, width: 100 }),
        column.create("품목유형", "ITEMCG", { width: 90, columnType: enumColumnTypes.combo, gpcd: 'DM100', align: 'center' }),
        column.create('품목코드', 'ITEMCD', { width: 120 }),
        column.create('품명', 'ITEMNM', { width: 300 }),
        column.create('재고', 'LOTQTY', { width: 100, columnType: enumColumnTypes.number, groupType: enumGrouping.sum }),
        column.split()
    ]);

    // 선택한 품목·창고의 LOT (체크한 LOT 를 이동수량만큼 이동)
    ItsGrid.Create('grid2', { isCheckBoxGrid: true, isSubTotalGrid: true }, [
        column.create('창고코드', 'WARECD', { width: 100, hidden: true }),
        column.create('창고명', 'WARENM', { width: 100, align: 'center' }),
        column.create('로트번호', 'LOTKEY', { width: 120, align: 'center' }),
        column.create('로트수량', 'LOTQTY', { width: 100, columnType: enumColumnTypes.number, groupType: enumGrouping.sum }),
        column.create('이동수량', 'MOVEQTY', { width: 100, columnType: enumColumnTypes.number, readOnly: false }),
        column.create('비고', 'REMARK', { width: 250, readOnly: false }),
        column.split()
    ]);

    // 수불내역 (이 화면 등록분 : 이동수량 수정·삭제)
    ItsGrid.Create('grid3', { isCheckBoxGrid: true, isSubTotalGrid: true }, [
        column.create('이동GROUPKEY', 'GROUPKEY', { width: 100, hidden: true }),
        column.create('이동일자', 'MOVEDATE', { width: 90, align: 'center' }),
        column.create('출고창고', 'OUTWARENM', { width: 110, align: 'center' }),
        column.create('입고창고', 'INWARENM', { width: 110, align: 'center' }),
        column.create('품목ID', 'ITEMID', { hidden: true, width: 100 }),
        column.create("품목유형", "ITEMCG", { width: 90, columnType: enumColumnTypes.combo, gpcd: 'DM100', align: 'center' }),
        column.create('품목코드', 'ITEMCD', { width: 120 }),
        column.create('품명', 'ITEMNM', { width: 250 }),
        column.create('로트번호', 'LOTKEY', { width: 120, align: 'center' }),
        column.create('이동수량', 'MOVEQTY', { width: 100, columnType: enumColumnTypes.number, groupType: enumGrouping.sum }),
        column.create('비고', 'REMARK', { width: 250 }),
        column.split()
    ]);

    ItsCombo.SetValue('cmb_FACTORYCD', '07');   // 공장 기본값 (onChanged 로 품목 find 법인·공장도 들어감)

    SHOW_SEARCH(0);
};

/* 탭에 맞는 조회조건만 보이기 : 이동등록(0) = 출고창고·품목유형·공장·품목, 수불내역(1) = 조회기간·출고창고·입고창고·품목유형·품목 + 삭제 버튼 */
function SHOW_SEARCH(tab) {
    if (tab == 1) {
        ItsDateRange.Show('dr_DATE');
        ItsCombo.Show('cmb_S_INWARE');
        ItsButton.Show('btn_DELETE');
        ItsCombo.Hide('cmb_FACTORYCD');
        return;
    }
    ItsDateRange.Hide('dr_DATE');
    ItsCombo.Hide('cmb_S_INWARE');
    ItsButton.Hide('btn_DELETE');
    ItsCombo.Show('cmb_FACTORYCD');
}

ItsTab.Event('tab1').onTabChanged = function (newPanel) {
    SHOW_SEARCH(newPanel);
};

/* 공장이 정해지면 품목 find 에 법인(REF01)·공장(REF03) 넣기. 법인코드는 공장 콤보 목록 줄의 REF01(DC_COMBO FACTORYCD) */
ItsCombo.Event('cmb_FACTORYCD').onChanged = function (value) {
    var companycd = $('#cmb_FACTORYCD').siblings('ul').children('li').filter('[data-value="' + value + '"]').attr('data-ref01');
    if (companycd == undefined || companycd == 'undefined') companycd = '';
    ItsFind.SetRef01('find_ITEMID', companycd);
    ItsFind.SetRef03('find_ITEMID', value);
};
/***************************************************************************************************************************************************************************** */
/* 조회 */
ItsButton.EventSearch = function () {
    if (ItsTab.GetIndex('tab1') == 1) {
        ItsGrid.Clear('grid3');

        var maria3 = new ItsMaria('LOT1002_R03', 'LIST_MOVE');

        maria3.AddPanel('sdiv1');

        maria3.CallProc();

        if (maria3.isError) {
            maria3.ShowErrMsg();
            return;
        }

        ItsGrid.SetStore('grid3', maria3.store);

        ItsGrid.Get('grid3').autoSizeColumns();
        ItsGrid.Get('grid3').columns[ItsGrid.$colIndex('grid3', 'REMARK')].width = 300;   // 자동맞춤 뒤 비고 폭 (비어 있으면 좁아짐)
        return;
    }

    ItsGrid.Clear('grid1');
    ItsGrid.Clear('grid2');

    var maria = new ItsMaria('LOT1002_R03', 'LIST_COMLOT_ITEM');

    maria.AddPanel('sdiv1');

    maria.CallProc();

    if (maria.isError) {
        maria.ShowErrMsg();
        return;
    }

    ItsGrid.SetStore('grid1', maria.store);

    ItsGrid.Get('grid1').autoSizeColumns();
};
/***************************************************************************************************************************************************************************** */
ItsGrid.Event('grid1').onSelect = function (rowIndex) {
    var maria = new ItsMaria('LOT1002_R03', 'LIST_COMLOT_LOTLIST');

    maria.AddRecord('grid1', rowIndex);

    maria.CallProc();

    if (maria.isError) {
        maria.ShowErrMsg();
        return;
    }

    ItsGrid.SetStore('grid2', maria.store);
    ItsGrid.Get('grid2').autoSizeColumns();
    ItsGrid.Get('grid2').columns[ItsGrid.$colIndex('grid2', 'REMARK')].width = 300;   // 자동맞춤 뒤 비고 폭 (비어 있으면 좁아짐)
}
/***************************************************************************************************************************************************************************** */
ItsButton.Event('btn_MOVE').onClick = function () {
    var row1 = ItsGrid.$GetRowIndex('grid1');
    if (row1 < 0 || ItsGrid.Length('grid1') == 0) {
        ItsMsg.Alert('이동할 품목을 선택하세요.');
        return;
    }

    var OUTWARE = ItsGrid.GetValue('grid1', row1, 'WARECD');
    var INWARE = ItsCombo.GetValue('cmb_INWARE');

    if (ItsDate.GetValue('date_MOVEDATE') == '') {
        ItsMsg.Alert('이동일자를 입력하세요.');
        return;
    }
    if (INWARE == '') {
        ItsMsg.Alert('입고창고를 선택하세요.');
        return;
    }
    if (INWARE == OUTWARE) {
        ItsMsg.Alert('출고창고와 입고창고가 같습니다.');
        return;
    }
    if (!ItsGrid.HasChecked('grid2')) {
        ItsMsg.Alert('이동할 LOT 를 선택하세요.');
        return;
    }

    ItsMsg.Confirm("창고이동 하시겠습니까?",
        function () {
            var cnt = 0;
            var maria = new ItsMaria('LOT1002_R03', 'MOVE_LOT');

            maria.AddParam('WARECD', OUTWARE);   // 출고창고 = 고른 줄의 창고
            maria.AddParam('MOVEDATE', ItsDate.GetValue('date_MOVEDATE'));
            maria.AddParam('INWARE', INWARE);

            for (var i = 0; i < ItsGrid.Length('grid2'); i++) {
                if (ItsGrid.IsChecked('grid2', i)) {
                    if (ItsGrid.GetValue('grid2', i, 'MOVEQTY') == '' || parseFloat(ItsGrid.GetValue('grid2', i, 'MOVEQTY')) <= 0) {
                        ItsMsg.Alert('이동수량을 입력하세요.');
                        return;
                    }
                    if (parseFloat(ItsGrid.GetValue('grid2', i, 'MOVEQTY')) > parseFloat(ItsGrid.GetValue('grid2', i, 'LOTQTY'))) {
                        ItsMsg.Alert('이동수량이 로트수량보다 많습니다.');
                        return;
                    }
                    maria.AddList('LOTKEYLIST', ItsGrid.GetValue('grid2', i, 'LOTKEY'));
                    maria.AddList('MOVEQTYLIST', ItsGrid.GetValue('grid2', i, 'MOVEQTY'));
                    maria.AddList('REMARKLIST', ItsGrid.GetValue('grid2', i, 'REMARK'));
                    cnt++;
                }
            }

            maria.CallProc();
            if (maria.isError) {
                maria.ShowErrMsg();
                return;
            }

            ItsGrid.UnCheckAll('grid2');

            ItsMsg.Toast(ItsMsg.CommonMsg.DisposeComplete(cnt));

            var current_index = ItsGrid.$GetRowIndex('grid1');

            ItsButton.EventSearch();

            ItsGrid.SelectRow('grid1', current_index);
        });
}

/***************************************************************************************************************************************************************************** */
/* 수불내역 : 이동 삭제 (체크한 줄, 재고 원복 + ERP D 송신) */
ItsButton.Event('btn_DELETE').onClick = function () {
    if (ItsTab.GetIndex('tab1') != 1) {
        ItsMsg.Alert('수불내역 탭에서 삭제할 이동을 체크하세요.');
        return;
    }
    if (!ItsGrid.HasChecked('grid3')) {
        ItsMsg.Alert('삭제할 이동을 선택하세요.');
        return;
    }

    ItsMsg.Confirm("체크한 이동을 삭제하시겠습니까?\n(입고창고 재고를 빼 출고창고로 되돌립니다.)",
        function () {
            var cnt = 0;
            var maria = new ItsMaria('LOT1002_R03', 'DEL_LOT');

            for (var i = 0; i < ItsGrid.Length('grid3'); i++) {
                if (ItsGrid.IsChecked('grid3', i)) {
                    maria.AddList('GROUPKEYLIST', ItsGrid.GetValue('grid3', i, 'GROUPKEY'));
                    maria.AddList('LOTKEYLIST', ItsGrid.GetValue('grid3', i, 'LOTKEY'));
                    cnt++;
                }
            }

            maria.CallProc();
            if (maria.isError) {
                maria.ShowErrMsg();
                return;
            }

            ItsMsg.Toast(ItsMsg.CommonMsg.DeleteComplete(cnt));

            ItsButton.EventSearch();
        });
}