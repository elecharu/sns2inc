/// <reference path="../../Script/reference.js" />


ItsPage.Load = function () {

    ItsGrid.Create('grid1', { isCheckBoxGrid: false, isSubTotalGrid: true }, [
        column.create('품목ID', 'ITEMID', { hidden: true, width: 120 }),
        column.create("품목유형", "ITEMCG", { width: 100, columnType: enumColumnTypes.combo, gpcd: 'DM100', align: 'center' }),
        column.create("공급구분", "ITEMSRC", { width: 100, columnType: enumColumnTypes.combo, gpcd: 'DM160', align: 'center', hidden: true }),
        column.create('품목코드', 'ITEMCD', { width: 120, align: 'center' }),
        column.create('품명', 'ITEMNM', { width: 300 }),
        column.create('규격', 'ITEMSPEC', { width: 120 }),
        column.create('현재고', 'SUMQTY', { width: 100, columnType: enumColumnTypes.number, decimalPrecision: 0 }),
        column.split()
    ]);

    ItsGrid.Create('grid1_LOTLIST', { isCheckBoxGrid: false, isSubTotalGrid: true }, [
        column.create('창고', 'WARENM', { width: 120 }),
        column.create('로트번호', 'LOTKEY', { width: 120 }),        
        column.create('로트수량', 'LOTQTY', { width: 100, columnType: enumColumnTypes.number, decimalPrecision: 0, groupType: enumGrouping.sum }),
        column.create("단위", "ITEMUNIT", { width: 100, columnType: enumColumnTypes.combo, gpcd: 'DM150', align: 'center' }),
        column.create('입고일자', 'PRDDATE', { width: 120 }),
        column.split()
    ]);

    ItsGrid.Create('grid2', { isCheckBoxGrid: true }, [
        column.create("품목유형", "ITEMCG", { width: 100, columnType: enumColumnTypes.combo, gpcd: 'DM100', align: 'center' }),
        column.create('품목ID', 'ITEMID', { hidden: true, width: 120, columnType: enumColumnTypes.find, readOnly: false }),        
        column.create('품목코드', 'ITEMCD', { width: 120, columnType: enumColumnTypes.find, readOnly: false }),
        column.create('품명', 'ITEMNM', { width: 300 }),
        column.create('로트번호', 'LOTKEY', { width: 120, readOnly: false }),
        column.create('입고수량', 'INQTY', { width: 100, columnType: enumColumnTypes.number, decimalPrecision: 0, readOnly: false }),
        column.split()
    ]);

    ItsFind.SetValue('find_EMPCD', ItsPage.EMPCD);
    ItsCombo.SetValue('cmb_FACTORYCD', '07');   // 공장 기본값 (onChanged 로 품목 find 법인·공장도 들어감)
};

/* 공장이 정해지면 품목 find 에 법인(REF01)·공장(REF03) 넣기. 법인코드는 공장 콤보 목록 줄의 REF01(DC_COMBO FACTORYCD) */
ItsCombo.Event('cmb_FACTORYCD').onChanged = function (value) {
    var companycd = $('#cmb_FACTORYCD').siblings('ul').children('li').filter('[data-value="' + value + '"]').attr('data-ref01');
    if (companycd == undefined || companycd == 'undefined') companycd = '';
    ItsFind.SetRef01('find_ITEMID', companycd);
    ItsFind.SetRef03('find_ITEMID', value);
};

/***********************************************************************************************************************************/
/* 조회 */
ItsButton.EventSearch = function () {
    ItsGrid.Clear('grid1');
    ItsGrid.Clear('grid2');

    var maria = new ItsMaria('LOT1002_R01', 'LIST_ITEM');

    maria.AddPanel('sdiv1');
    maria.AddParam('COMPANYCD', ItsFind.GetRef01('find_ITEMID'));   // 법인 = 선택한 공장의 법인코드

    maria.CallProc();

    if (maria.isError) {
        maria.ShowErrMsg();
        return;
    }

    ItsGrid.SetStore('grid1', maria.store);

    ItsGrid.Get('grid1').autoSizeColumns();
};

ItsGrid.Event('grid1').onSelect = function (rowIndex) {
    var maria = new ItsMaria('LOT1002_R01', 'LIST_COMLOT_LOTLIST');

    maria.AddRecord('grid1', rowIndex);

    maria.CallProc();

    if (maria.isError) {
        maria.ShowErrMsg();
        return;
    }

    ItsGrid.SetStore('grid1_LOTLIST', maria.store);

    ItsGrid.Get('grid1_LOTLIST').autoSizeColumns();
}
/***********************************************************************************************************************************/
ItsButton.EventAdd = function () {
    ItsPop.Open('pop1');
}

//팝업 저장버튼 이벤트
ItsPop.Event('pop1').onAddBtnClick = function () {
    var count_row = ItsNum.GetValue('num_row');
    var indx = ItsGrid.Length('grid2');

    for (var i = 0; i < count_row; i++) {
        ItsGrid.AddRow('grid2', indx + i);
    }

    ItsPop.Close('pop1');
}

//팝업 취소버튼
ItsPop.Event('pop1').onCancelBtnClick = function () {
    ItsPop.Close('pop1');
}
/***********************************************************************************************************************************/
ItsButton.Event('btn_IN_ETC').onClick = function () {
    if (ItsFind.GetValue('find_WARECD') == '') {
        ItsMsg.Alert('입고창고를 선택하세요.');
        return;
    }

    ItsMsg.Confirm("기타입고처리 하시겠습니까?",
        function () {
            var cnt = 0;
            var maria = new ItsMaria('LOT1002_R01', 'ETC_IN');

            maria.AddParam('INDATE', ItsDate.GetValue('date_INDATE'));
            maria.AddParam('WARECD', ItsFind.GetValue('find_WARECD'));
            maria.AddParam('ETCTP', ItsCombo.GetValue('cmb_ETCTP'));   // 입고구분(ETCTP). INTP 는 IO_ETC_IN 에서 99 고정
            maria.AddParam('EMPCD', ItsFind.GetValue('find_EMPCD'));
            maria.AddParam('REMARK', ItsText.GetValue('txt_REMARK'));

            for (var i = 0; i < ItsGrid.Length('grid2'); i++) {
                if (ItsGrid.IsChecked('grid2', i)) {

                    if (ItsGrid.GetValue('grid2', i, 'INQTY') == '') {
                        ItsMsg.Alert('입고수량을 입력하세요.');
                        return;
                    }

                    maria.AddList('ITEMID_LIST', ItsGrid.GetValue('grid2', i, 'ITEMID'));
                    maria.AddList('LOTKEYLIST', ItsGrid.GetValue('grid2', i, 'LOTKEY'));
                    maria.AddList('INQTYLIST', ItsGrid.GetValue('grid2', i, 'INQTY'));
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
/***********************************************************************************************************************************/
ItsGrid.Event('grid2').onDoubleClick = function (rowIndex, field) {
    ItsGrid.Event('grid2').onKeydownEnter(rowIndex, field);
}

ItsGrid.Event('grid2').onKeydownEnter = function (rowIndex, field) {
    if (field == 'ITEMCD' || field == 'ITEMID') {
        var gpcd_find = 'ITEMID';

        // 품목코드 팝업 
        ItsPop.OpenFindCOM({
            gpcd: gpcd_find, keyword: ItsGrid.GetValue('grid2', rowIndex, field)
        }
            , function (res) {
                ItsGrid.SetValue('grid2', rowIndex, 'ITEMID', res['CODE']);
                ItsGrid.SetValue('grid2', rowIndex, 'ITEMCD', res['NAME']);
                ItsGrid.SetValue('grid2', rowIndex, 'ITEMNM', res['REF01']);
                ItsGrid.SetValue('grid2', rowIndex, 'ITEMCG', res['REF02']);
                ItsGrid.CheckRow('grid2', rowIndex);
            });
    }
}

// 데이터 복사 후 품목정보 조회
ItsGrid.Event('grid2').onChanged = function (rowIndex, field, newValue) {
    if (field == 'ITEMID') {
        var maria = new ItsMaria('LOT1002_R01', 'INFO_ITEM');
        maria.AddParam('ITEMID', newValue);
        maria.CallProc();
        if (maria.isError) {
            maria.ShowErrMsg();
            return;
        }

        if (maria.store.Length() > 0) {
            ItsGrid.SetValue('grid2', rowIndex, 'ITEMID', maria.store.data[0]["ITEMID"]);
            ItsGrid.SetValue('grid2', rowIndex, 'ITEMCD', maria.store.data[0]["ITEMCD"]);
            ItsGrid.SetValue('grid2', rowIndex, 'ITEMNM', maria.store.data[0]["ITEMNM"]);
            ItsGrid.SetValue('grid2', rowIndex, 'ITEMCG', maria.store.data[0]["ITEMCG"]);
        } else {
            ItsGrid.SetValue('grid2', rowIndex, 'ITEMID', '');
            ItsGrid.SetValue('grid2', rowIndex, 'ITEMCD', '');
            ItsGrid.SetValue('grid2', rowIndex, 'ITEMNM', '');
            ItsGrid.SetValue('grid2', rowIndex, 'ITEMCG', '');
        }
    }
}
/***********************************************************************************************************************************/