

/// <reference path="../../Script/reference.js" />

/* 페이지 접근 시 수행 */
ItsPage.Load = function () {

    // 2026-11-30 셀병합 없앰 (그리드 allowMerging 을 빼서 기본값 ColumnHeaders: 머리줄 묶음 제목만 합침)
    ItsGrid.Create('grid1', { isCheckBoxGrid: true, isSubTotalGrid: false }, [
        column.create('작업장', 'LINENM', { width: 70, align: 'center' }),
        column.create('품목ID', 'ITEMID', { width: 100, align: 'center' }),
        column.create('품목코드', 'ITEMCD', { width: 150}),
        column.create('품명', 'ITEMNM', { width: 220 }),    
        column.create('규격', 'ITEMSPEC', { width: 200 }),
        column.create('공정', 'PRCNM', { width: 100, align: 'center' }),
        column.create('라인', 'EQMNM', { width: 100, align: 'center' }),

        column.create('CT', 'CT', { width: 70, columnType: enumColumnTypes.number, decimalPrecision: 1 }),  
        column.create('효율', 'EFFI', { width: 70, columnType: enumColumnTypes.number, decimalPrecision: 1 }),  
        column.create('UPH', 'UPH', { width: 70, columnType: enumColumnTypes.number, decimalPrecision: 1 }),      
        column.create('1S수량', 'ONESQTY', { width: 70, columnType: enumColumnTypes.number, decimalPrecision: 0, backColor: enumColor.greenLight2 }),      

        column.create('월생산계획수량', 'PLANQTY', { width: 90, columnType: enumColumnTypes.number, decimalPrecision: 0 }),      
        column.create('월생산수량', 'GOODQTY', { width: 80, columnType: enumColumnTypes.number, decimalPrecision: 0 }),      
        column.create('추가수주량', 'ADDSALQTY', { width: 80, columnType: enumColumnTypes.number, decimalPrecision: 0 }),      
        column.create('추가생산계획량', 'ADDPLANQTY', { width: 80, columnType: enumColumnTypes.number, decimalPrecision: 0 }),
        column.create('추가', 'OPENPOP_ADDPLAN', { width: 50, columnType: enumColumnTypes.button, iconCls: 'fa-plus'}),
        column.create('월계획잔량', 'LEFTPLANQTY', { width: 80, columnType: enumColumnTypes.number, decimalPrecision: 0, backColor: enumColor.greenLight2 }),      

        column.band('', {}, [
            column.create('주간합계', 'SUM_PLAN', { width: 80, align: 'center', backColor: enumColor.yellowLight2, align: 'right' }),            
        ]),
        column.band('1일', {}, [
            column.create('주', 'PLAN_1_DAY', { width: 60, align: 'center' }),
            column.create('야', 'PLAN_1_NIGHT', { width: 60, align: 'center' }),
        ]),
        column.band('2일', {}, [
            column.create('주', 'PLAN_2_DAY', { width: 60, align: 'center'}),
            column.create('야', 'PLAN_2_NIGHT', { width: 60, align: 'center' }),
        ]),
        column.band('3일', {}, [
            column.create('주', 'PLAN_3_DAY', { width: 60, align: 'center'}),
            column.create('야', 'PLAN_3_NIGHT', { width: 60, align: 'center', }),
        ]),
        column.band('4일', {}, [
            column.create('주', 'PLAN_4_DAY', { width: 60, align: 'center' }),
            column.create('야', 'PLAN_4_NIGHT', { width: 60, align: 'center' }),
        ]),
        column.band('5일', {}, [
            column.create('주', 'PLAN_5_DAY', { width: 60, align: 'center'}),
            column.create('야', 'PLAN_5_NIGHT', { width: 60, align: 'center' }),
        ]),
        column.band('6일', {}, [
            column.create('주', 'PLAN_6_DAY', { width: 60, align: 'center' }),
            column.create('야', 'PLAN_6_NIGHT', { width: 60, align: 'center' }),
        ]),
        column.band('7일', {}, [
            column.create('주', 'PLAN_7_DAY', { width: 60, align: 'center' }),
            column.create('야', 'PLAN_7_NIGHT', { width: 60, align: 'center' }),
        ]),
        column.band('8일', {}, [
            column.create('주', 'PLAN_8_DAY', { width: 60, align: 'center' }),
            column.create('야', 'PLAN_8_NIGHT', { width: 60, align: 'center' }),
        ]),
        column.band('9일', {}, [
            column.create('주', 'PLAN_9_DAY', { width: 60, align: 'center'}),
            column.create('야', 'PLAN_9_NIGHT', { width: 60, align: 'center' }),
        ]),
        column.band('10일', {}, [
            column.create('주', 'PLAN_10_DAY', { width: 60, align: 'center'}),
            column.create('야', 'PLAN_10_NIGHT', { width: 60, align: 'center'}),
        ]),

        column.band('11일', {}, [
            column.create('주', 'PLAN_11_DAY', { width: 60, align: 'center' }),
            column.create('야', 'PLAN_11_NIGHT', { width: 60, align: 'center'}),
        ]),
        column.band('12일', {}, [
            column.create('주', 'PLAN_12_DAY', { width: 60, align: 'center'  }),
            column.create('야', 'PLAN_12_NIGHT', { width: 60, align: 'center'  }),
        ]),
        column.band('13일', {}, [
            column.create('주', 'PLAN_13_DAY', { width: 60, align: 'center'  }),
            column.create('야', 'PLAN_13_NIGHT', { width: 60, align: 'center'  }),
        ]),
        column.band('14일', {}, [
            column.create('주', 'PLAN_14_DAY', { width: 60, align: 'center' }),
            column.create('야', 'PLAN_14_NIGHT', { width: 60, align: 'center'  }),
        ]),
        column.band('15일', {}, [
            column.create('주', 'PLAN_15_DAY', { width: 60, align: 'center'  }),
            column.create('야', 'PLAN_15_NIGHT', { width: 60, align: 'center'  }),
        ]),
        column.band('16일', {}, [
            column.create('주', 'PLAN_16_DAY', { width: 60, align: 'center'  }),
            column.create('야', 'PLAN_16_NIGHT', { width: 60, align: 'center'  }),
        ]),
        column.band('17일', {}, [
            column.create('주', 'PLAN_17_DAY', { width: 60, align: 'center'  }),
            column.create('야', 'PLAN_17_NIGHT', { width: 60, align: 'center'  }),
        ]),
        column.band('18일', {}, [
            column.create('주', 'PLAN_18_DAY', { width: 60, align: 'center'  }),
            column.create('야', 'PLAN_18_NIGHT', { width: 60, align: 'center'  }),
        ]),
        column.band('19일', {}, [
            column.create('주', 'PLAN_19_DAY', { width: 60, align: 'center'  }),
            column.create('야', 'PLAN_19_NIGHT', { width: 60, align: 'center'  }),
        ]),
        column.band('20일', {}, [
            column.create('주', 'PLAN_20_DAY', { width: 60, align: 'center'  }),
            column.create('야', 'PLAN_20_NIGHT', { width: 60, align: 'center'  }),
        ]),

        column.band('21일', {}, [
            column.create('주', 'PLAN_21_DAY', { width: 60, align: 'center'  }),
            column.create('야', 'PLAN_21_NIGHT', { width: 60, align: 'center'  }),
        ]),
        column.band('22일', {}, [
            column.create('주', 'PLAN_22_DAY', { width: 60, align: 'center'  }),
            column.create('야', 'PLAN_22_NIGHT', { width: 60, align: 'center'  }),
        ]),
        column.band('23일', {}, [
            column.create('주', 'PLAN_23_DAY', { width: 60, align: 'center'  }),
            column.create('야', 'PLAN_23_NIGHT', { width: 60, align: 'center'  }),
        ]),
        column.band('24일', {}, [
            column.create('주', 'PLAN_24_DAY', { width: 60, align: 'center' }),
            column.create('야', 'PLAN_24_NIGHT', { width: 60, align: 'center'  }),
        ]),
        column.band('25일', {}, [
            column.create('주', 'PLAN_25_DAY', { width: 60, align: 'center'  }),
            column.create('야', 'PLAN_25_NIGHT', { width: 60, align: 'center'  }),
        ]),
        column.band('26일', {}, [
            column.create('주', 'PLAN_26_DAY', { width: 60, align: 'center'  }),
            column.create('야', 'PLAN_26_NIGHT', { width: 60, align: 'center'  }),
        ]),
        column.band('27일', {}, [
            column.create('주', 'PLAN_27_DAY', { width: 60, align: 'center'  }),
            column.create('야', 'PLAN_27_NIGHT', { width: 60, align: 'center'  }),
        ]),
        column.band('28일', {}, [
            column.create('주', 'PLAN_28_DAY', { width: 60, align: 'center'  }),
            column.create('야', 'PLAN_28_NIGHT', { width: 60, align: 'center' }),
        ]),
        column.band('29일', {}, [
            column.create('주', 'PLAN_29_DAY', { width: 60, align: 'center'  }),
            column.create('야', 'PLAN_29_NIGHT', { width: 60, align: 'center'  }),
        ]),
        column.band('30일', {}, [
            column.create('주', 'PLAN_30_DAY', { width: 60, align: 'center'  }),
            column.create('야', 'PLAN_30_NIGHT', { width: 60, align: 'center'  }),
        ]),
        column.band('31일', {}, [
            column.create('주', 'PLAN_31_DAY', { width: 60, align: 'center'  }),
            column.create('야', 'PLAN_31_NIGHT', { width: 60, align: 'center'  }),
        ]),

        column.split()
    ]);

    // 체크박스 컬럼을 주간합계 우측으로 이동
    var $grid = ItsGrid.Get('grid1');
    $grid.columns.moveElement($grid.getColumn('isRowCheck').index, $grid.getColumn('SUM_PLAN').index);

    // 2026-12-02 작업장 ~ 1S수량 까지 고정 (좌우 스크롤해도 보임). 체크박스 칸을 옮긴 뒤라 1S수량 위치로 센다
    $grid.frozenColumns = $grid.getColumn('ONESQTY').index + 1;

    ItsCombo.SetValue('sdiv1_cmb_FACTORYCD', '07');   // 공장 기본값 (onChanged 로 품목 find 법인·공장도 들어감)
    ItsMonth.SetValue('month_BASEMONTH', new Date().toLocaleDateString('en-CA').substr(0, 7));   // 2026-12-02 기준월 기본값: 오늘이 속한 달
};
/**********************************************************************************************************************************************************/
/* 공장이 정해지면 품목 find 에 법인(REF01)·공장(REF03) 넣기. 법인코드는 공장 콤보 목록 줄의 REF01(DC_COMBO FACTORYCD) */
ItsCombo.Event('sdiv1_cmb_FACTORYCD').onChanged = function (value) {
    var companycd = $('#sdiv1_cmb_FACTORYCD').siblings('ul').children('li').filter('[data-value="' + value + '"]').attr('data-ref01');
    if (companycd == undefined || companycd == 'undefined') companycd = '';
    ItsFind.SetRef01('sdiv1_find_ITEMID', companycd);
    ItsFind.SetRef03('sdiv1_find_ITEMID', value);
};
/**********************************************************************************************************************************************************/
/* 조회 */
ItsButton.EventSearch = function () {
    ItsGrid.Clear('grid1');

    var maria = new ItsMaria('PRD1001_R02', 'LIST_WEEKPLAN');

    maria.AddPanel('sdiv1');

    maria.CallProc();

    if (maria.isError) {
        maria.ShowErrMsg();
        return;
    }

    ItsGrid.SetStore('grid1', maria.store);
    //ItsGrid.Get('grid1').autoSizeColumns();    

    ItsMsg.Toast(ItsMsg.CommonMsg.SearchComplete(maria.store.Length()));

    SET_BANDNAME();

    for (var i = 0; i < ItsGrid.Length('grid1'); i++) {
        SUM_WEEKPLAN(i); // 주간생산계획 합계 계산
    }
};

// 주간 생산계획 저장
ItsButton.EventSave = function () {
    ItsMsg.Confirm("주간 생산계획을 [저장] 하시겠습니까?", function () {
        var maria = new ItsMaria('PRD1001_R02', 'SAVE_WEEKPLAN');

        maria.AddPanel('sdiv1');

        for (var i = 0; i < ItsGrid.Length('grid1'); i++) {
            if (ItsGrid.IsChecked('grid1', i)) {
                maria.AddList('ITEMID_LIST', ItsGrid.GetValue('grid1', i, 'ITEMID'));
                maria.AddList('EQMCD_LIST', ItsGrid.GetValue('grid1', i, 'EQMCD'));
                maria.AddList('CT_LIST', ItsGrid.GetValue('grid1', i, 'CT'));
                maria.AddList('EFFI_LIST', ItsGrid.GetValue('grid1', i, 'EFFI'));
                maria.AddList('UPH_LIST', ItsGrid.GetValue('grid1', i, 'UPH'));
                maria.AddList('ONESQTY_LIST', ItsGrid.GetValue('grid1', i, 'ONESQTY'));

                maria.AddList('PLAN_1_DAY_LIST', ItsGrid.GetValue('grid1', i, 'PLAN_1_DAY'));
                maria.AddList('PLAN_1_NIGHT_LIST', ItsGrid.GetValue('grid1', i, 'PLAN_1_NIGHT'));
                maria.AddList('PLAN_2_DAY_LIST', ItsGrid.GetValue('grid1', i, 'PLAN_2_DAY'));
                maria.AddList('PLAN_2_NIGHT_LIST', ItsGrid.GetValue('grid1', i, 'PLAN_2_NIGHT'));
                maria.AddList('PLAN_3_DAY_LIST', ItsGrid.GetValue('grid1', i, 'PLAN_3_DAY'));
                maria.AddList('PLAN_3_NIGHT_LIST', ItsGrid.GetValue('grid1', i, 'PLAN_3_NIGHT'));
                maria.AddList('PLAN_4_DAY_LIST', ItsGrid.GetValue('grid1', i, 'PLAN_4_DAY'));
                maria.AddList('PLAN_4_NIGHT_LIST', ItsGrid.GetValue('grid1', i, 'PLAN_4_NIGHT'));
                maria.AddList('PLAN_5_DAY_LIST', ItsGrid.GetValue('grid1', i, 'PLAN_5_DAY'));
                maria.AddList('PLAN_5_NIGHT_LIST', ItsGrid.GetValue('grid1', i, 'PLAN_5_NIGHT'));
                maria.AddList('PLAN_6_DAY_LIST', ItsGrid.GetValue('grid1', i, 'PLAN_6_DAY'));
                maria.AddList('PLAN_6_NIGHT_LIST', ItsGrid.GetValue('grid1', i, 'PLAN_6_NIGHT'));
                maria.AddList('PLAN_7_DAY_LIST', ItsGrid.GetValue('grid1', i, 'PLAN_7_DAY'));
                maria.AddList('PLAN_7_NIGHT_LIST', ItsGrid.GetValue('grid1', i, 'PLAN_7_NIGHT'));
                maria.AddList('PLAN_8_DAY_LIST', ItsGrid.GetValue('grid1', i, 'PLAN_8_DAY'));
                maria.AddList('PLAN_8_NIGHT_LIST', ItsGrid.GetValue('grid1', i, 'PLAN_8_NIGHT'));
                maria.AddList('PLAN_9_DAY_LIST', ItsGrid.GetValue('grid1', i, 'PLAN_9_DAY'));
                maria.AddList('PLAN_9_NIGHT_LIST', ItsGrid.GetValue('grid1', i, 'PLAN_9_NIGHT'));
                maria.AddList('PLAN_10_DAY_LIST', ItsGrid.GetValue('grid1', i, 'PLAN_10_DAY'));
                maria.AddList('PLAN_10_NIGHT_LIST', ItsGrid.GetValue('grid1', i, 'PLAN_10_NIGHT'));

                maria.AddList('PLAN_11_DAY_LIST', ItsGrid.GetValue('grid1', i, 'PLAN_11_DAY'));
                maria.AddList('PLAN_11_NIGHT_LIST', ItsGrid.GetValue('grid1', i, 'PLAN_11_NIGHT'));
                maria.AddList('PLAN_12_DAY_LIST', ItsGrid.GetValue('grid1', i, 'PLAN_12_DAY'));
                maria.AddList('PLAN_12_NIGHT_LIST', ItsGrid.GetValue('grid1', i, 'PLAN_12_NIGHT'));
                maria.AddList('PLAN_13_DAY_LIST', ItsGrid.GetValue('grid1', i, 'PLAN_13_DAY'));
                maria.AddList('PLAN_13_NIGHT_LIST', ItsGrid.GetValue('grid1', i, 'PLAN_13_NIGHT'));
                maria.AddList('PLAN_14_DAY_LIST', ItsGrid.GetValue('grid1', i, 'PLAN_14_DAY'));
                maria.AddList('PLAN_14_NIGHT_LIST', ItsGrid.GetValue('grid1', i, 'PLAN_14_NIGHT'));
                maria.AddList('PLAN_15_DAY_LIST', ItsGrid.GetValue('grid1', i, 'PLAN_15_DAY'));
                maria.AddList('PLAN_15_NIGHT_LIST', ItsGrid.GetValue('grid1', i, 'PLAN_15_NIGHT'));
                maria.AddList('PLAN_16_DAY_LIST', ItsGrid.GetValue('grid1', i, 'PLAN_16_DAY'));
                maria.AddList('PLAN_16_NIGHT_LIST', ItsGrid.GetValue('grid1', i, 'PLAN_16_NIGHT'));
                maria.AddList('PLAN_17_DAY_LIST', ItsGrid.GetValue('grid1', i, 'PLAN_17_DAY'));
                maria.AddList('PLAN_17_NIGHT_LIST', ItsGrid.GetValue('grid1', i, 'PLAN_17_NIGHT'));
                maria.AddList('PLAN_18_DAY_LIST', ItsGrid.GetValue('grid1', i, 'PLAN_18_DAY'));
                maria.AddList('PLAN_18_NIGHT_LIST', ItsGrid.GetValue('grid1', i, 'PLAN_18_NIGHT'));
                maria.AddList('PLAN_19_DAY_LIST', ItsGrid.GetValue('grid1', i, 'PLAN_19_DAY'));
                maria.AddList('PLAN_19_NIGHT_LIST', ItsGrid.GetValue('grid1', i, 'PLAN_19_NIGHT'));
                maria.AddList('PLAN_20_DAY_LIST', ItsGrid.GetValue('grid1', i, 'PLAN_20_DAY'));
                maria.AddList('PLAN_20_NIGHT_LIST', ItsGrid.GetValue('grid1', i, 'PLAN_20_NIGHT'));

                maria.AddList('PLAN_21_DAY_LIST', ItsGrid.GetValue('grid1', i, 'PLAN_21_DAY'));
                maria.AddList('PLAN_21_NIGHT_LIST', ItsGrid.GetValue('grid1', i, 'PLAN_21_NIGHT'));
                maria.AddList('PLAN_22_DAY_LIST', ItsGrid.GetValue('grid1', i, 'PLAN_22_DAY'));
                maria.AddList('PLAN_22_NIGHT_LIST', ItsGrid.GetValue('grid1', i, 'PLAN_22_NIGHT'));
                maria.AddList('PLAN_23_DAY_LIST', ItsGrid.GetValue('grid1', i, 'PLAN_23_DAY'));
                maria.AddList('PLAN_23_NIGHT_LIST', ItsGrid.GetValue('grid1', i, 'PLAN_23_NIGHT'));
                maria.AddList('PLAN_24_DAY_LIST', ItsGrid.GetValue('grid1', i, 'PLAN_24_DAY'));
                maria.AddList('PLAN_24_NIGHT_LIST', ItsGrid.GetValue('grid1', i, 'PLAN_24_NIGHT'));
                maria.AddList('PLAN_25_DAY_LIST', ItsGrid.GetValue('grid1', i, 'PLAN_25_DAY'));
                maria.AddList('PLAN_25_NIGHT_LIST', ItsGrid.GetValue('grid1', i, 'PLAN_25_NIGHT'));
                maria.AddList('PLAN_26_DAY_LIST', ItsGrid.GetValue('grid1', i, 'PLAN_26_DAY'));
                maria.AddList('PLAN_26_NIGHT_LIST', ItsGrid.GetValue('grid1', i, 'PLAN_26_NIGHT'));
                maria.AddList('PLAN_27_DAY_LIST', ItsGrid.GetValue('grid1', i, 'PLAN_27_DAY'));
                maria.AddList('PLAN_27_NIGHT_LIST', ItsGrid.GetValue('grid1', i, 'PLAN_27_NIGHT'));
                maria.AddList('PLAN_28_DAY_LIST', ItsGrid.GetValue('grid1', i, 'PLAN_28_DAY'));
                maria.AddList('PLAN_28_NIGHT_LIST', ItsGrid.GetValue('grid1', i, 'PLAN_28_NIGHT'));
                maria.AddList('PLAN_29_DAY_LIST', ItsGrid.GetValue('grid1', i, 'PLAN_29_DAY'));
                maria.AddList('PLAN_29_NIGHT_LIST', ItsGrid.GetValue('grid1', i, 'PLAN_29_NIGHT'));
                maria.AddList('PLAN_30_DAY_LIST', ItsGrid.GetValue('grid1', i, 'PLAN_30_DAY'));
                maria.AddList('PLAN_30_NIGHT_LIST', ItsGrid.GetValue('grid1', i, 'PLAN_30_NIGHT'));
                maria.AddList('PLAN_31_DAY_LIST', ItsGrid.GetValue('grid1', i, 'PLAN_31_DAY'));
                maria.AddList('PLAN_31_NIGHT_LIST', ItsGrid.GetValue('grid1', i, 'PLAN_31_NIGHT'));
            }
        }

        maria.CallProc();

        if (maria.isError) {
            maria.ShowErrMsg();
            return;
        }

        ItsButton.EventSearch();
    })
}

/**********************************************************************************************************************************************************/
var ADDPLAN_ROW = -1;   // 2026-12-02 [추가] 를 누른 줄 (등록 때 선택된 줄이 아니라 이 줄의 품목·라인으로 저장)

ItsGrid.Event('grid1').onButtonClick = function (rowindex, field) {
    if (field == 'OPENPOP_ADDPLAN') {
        ADDPLAN_ROW = rowindex;
        ItsMonth.SetValue('month_ADDMONTH', ItsMonth.GetValue('month_BASEMONTH'));   // 2026-12-02 추가월 기본값 = 기준월
        ItsPop.Open('pop_ADDPLAN');
    }
};

ItsGrid.Event('grid1').onChanged = function (rowIndex, field, newValue, oldValue, type) {
    if (field == 'PLAN_1_DAY' || field == 'PLAN_1_NIGHT' || field == 'PLAN_2_DAY' || field == 'PLAN_2_NIGHT' || field == 'PLAN_3_DAY' || field == 'PLAN_3_NIGHT' ||
        field == 'PLAN_4_DAY' || field == 'PLAN_4_NIGHT' || field == 'PLAN_5_DAY' || field == 'PLAN_5_NIGHT' || field == 'PLAN_6_DAY' || field == 'PLAN_6_NIGHT' ||
        field == 'PLAN_7_DAY' || field == 'PLAN_7_NIGHT' || field == 'PLAN_8_DAY' || field == 'PLAN_8_NIGHT' || field == 'PLAN_9_DAY' || field == 'PLAN_9_NIGHT' ||
        field == 'PLAN_10_DAY' || field == 'PLAN_10_NIGHT' ||
        field == 'PLAN_11_DAY' || field == 'PLAN_11_NIGHT' || field == 'PLAN_12_DAY' || field == 'PLAN_12_NIGHT' || field == 'PLAN_13_DAY' || field == 'PLAN_13_NIGHT' ||
        field == 'PLAN_14_DAY' || field == 'PLAN_14_NIGHT' || field == 'PLAN_15_DAY' || field == 'PLAN_15_NIGHT' || field == 'PLAN_16_DAY' || field == 'PLAN_16_NIGHT' ||
        field == 'PLAN_17_DAY' || field == 'PLAN_17_NIGHT' || field == 'PLAN_18_DAY' || field == 'PLAN_18_NIGHT' || field == 'PLAN_19_DAY' || field == 'PLAN_19_NIGHT' ||
        field == 'PLAN_20_DAY' || field == 'PLAN_20_NIGHT' ||
        field == 'PLAN_21_DAY' || field == 'PLAN_21_NIGHT' || field == 'PLAN_22_DAY' || field == 'PLAN_22_NIGHT' || field == 'PLAN_23_DAY' || field == 'PLAN_23_NIGHT' ||
        field == 'PLAN_24_DAY' || field == 'PLAN_24_NIGHT' || field == 'PLAN_25_DAY' || field == 'PLAN_25_NIGHT' || field == 'PLAN_26_DAY' || field == 'PLAN_26_NIGHT' ||
        field == 'PLAN_27_DAY' || field == 'PLAN_27_NIGHT' || field == 'PLAN_28_DAY' || field == 'PLAN_28_NIGHT' || field == 'PLAN_29_DAY' || field == 'PLAN_29_NIGHT' ||
        field == 'PLAN_30_DAY' || field == 'PLAN_30_NIGHT' || field == 'PLAN_31_DAY' || field == 'PLAN_31_NIGHT') {
        SUM_WEEKPLAN(rowIndex);
    }
};
/**********************************************************************************************************************************************************/
// 1S수량 입력
ItsButton.Event('btn_INPUT_ONESQTY').onClick = function () {
    for (var i = 0; i < ItsGrid.Length('grid1'); i++) {
        if (ItsGrid.IsChecked('grid1', i)) {
            var ONESQTY = ItsGrid.GetValue('grid1', i, 'ONESQTY');
            var LEFTPLANQTY = ItsGrid.GetValue('grid1', i, 'LEFTPLANQTY');
            var SUM_INPUT = 0;

            if (ONESQTY == 0 || LEFTPLANQTY == 0) {
                continue;
            }

            for (var j = 0; j < 31; j++) {
                if (SUM_INPUT >= LEFTPLANQTY)
                    break;

                // 2026-11-30 지난 일자(오늘 이전)는 건너뜀
                if (IS_PAST_PLANDAY(j))
                    continue;

                // 2026-12-02 기준월이 아닌 일자는 건너뜀 (저장도 안 됨)
                if (!IS_BASEMONTH_PLANDAY(j))
                    continue;

                // 주간
                var field_PLAN_DAY = 'PLAN_' + (j + 1) + '_DAY';

                if (ItsGrid.Get('grid1').columns[ItsGrid.$colIndex('grid1', field_PLAN_DAY)].visible) {
                    var field_WORKTIME_DAY = 'WORKTIME_' + (j + 1) + '_DAY';
                    var WORKTIME_DAY = ItsGrid.GetValue('grid1', i, field_WORKTIME_DAY);

                    if (WORKTIME_DAY > 0) {
                        // 마지막 셀은 (월계획잔량 - 총입력량) 만큼만 입력
                        var INPUT_DAY = Math.min(ONESQTY, LEFTPLANQTY - SUM_INPUT);
                        ItsGrid.SetValue('grid1', i, field_PLAN_DAY, INPUT_DAY);
                        SUM_INPUT = SUM_INPUT + INPUT_DAY;
                    }
                }

                if (SUM_INPUT >= LEFTPLANQTY)
                    break;

                // 야간
                var field_PLAN_NIGHT = 'PLAN_' + (j + 1) + '_NIGHT';

                if (ItsGrid.Get('grid1').columns[ItsGrid.$colIndex('grid1', field_PLAN_NIGHT)].visible) {
                    var field_WORKTIME_NIGHT = 'WORKTIME_' + (j + 1) + '_NIGHT';
                    var WORKTIME_NIGHT = ItsGrid.GetValue('grid1', i, field_WORKTIME_NIGHT);

                    if (WORKTIME_NIGHT > 0) {
                        // 마지막 셀은 (월계획잔량 - 총입력량) 만큼만 입력
                        var INPUT_NIGHT = Math.min(ONESQTY, LEFTPLANQTY - SUM_INPUT);
                        ItsGrid.SetValue('grid1', i, field_PLAN_NIGHT, INPUT_NIGHT);
                        SUM_INPUT = SUM_INPUT + INPUT_NIGHT;
                    }
                }
            }

            SUM_WEEKPLAN(i); // 주간생산계획 합계 계산
        }
    }
}

// 계획정지 입력
// 2026-12-02 체크한 줄의 남은 일자 전부 → 그리드에서 선택한 셀 범위에만 (사용자 지시)
//   일자 칸(PLAN_n_DAY / PLAN_n_NIGHT)만, 숨긴 칸·읽기 전용 칸(지난 일자, 근무시간 없는 날)은 건너뜀
//   저장은 체크한 줄만 하므로 계획정지를 넣은 줄은 체크하고 주간합계를 다시 계산
ItsButton.Event('btn_INPUT_PLANSTOP').onClick = function () {
    var $grid = ItsGrid.Get('grid1');
    var sel = $grid.selection;

    if (ItsGrid.Length('grid1') == 0 || sel == null || sel.row < 0 || sel.col < 0) {
        ItsMsg.Alert('계획정지를 넣을 일자 칸을 선택하세요.');
        return;
    }

    var row1 = Math.min(sel.row, sel.row2), row2 = Math.max(sel.row, sel.row2);
    var col1 = Math.min(sel.col, sel.col2), col2 = Math.max(sel.col, sel.col2);
    var planField = /^PLAN_\d+_(DAY|NIGHT)$/;
    var CNT = 0;

    for (var i = row1; i <= row2; i++) {
        var rowCnt = 0;

        for (var c = col1; c <= col2; c++) {
            var col = $grid.columns[c];
            if (!col || !planField.test(col.binding) || !col.visible || col.isReadOnly)
                continue;

            ItsGrid.SetValue('grid1', i, col.binding, '계획정지');
            rowCnt++;
        }

        if (rowCnt > 0) {
            ItsGrid.CheckRow('grid1', i);
            SUM_WEEKPLAN(i); // 주간생산계획 합계 계산
            CNT += rowCnt;
        }
    }

    if (CNT == 0) {
        ItsMsg.Alert('계획정지를 넣을 일자 칸을 선택하세요.\n(지난 일자·근무시간 없는 날은 넣을 수 없습니다.)');
        return;
    }

    $grid.refresh();
}

// 생산계획 추가
ItsButton.Event('btn_ADDPLAN').onClick = function () {
    if (ADDPLAN_ROW < 0 || ADDPLAN_ROW >= ItsGrid.Length('grid1')) {
        ItsMsg.Alert('추가할 줄의 [추가] 버튼을 다시 눌러주세요.');
        return;
    }
    var row = ADDPLAN_ROW;

    ItsMsg.Confirm("추가생산계획을 [등록] 하시겠습니까?", function () {
        var maria = new ItsMaria('PRD1001_R02', 'ADDPLAN');

        maria.AddPanel('pdiv1');
        maria.AddParam('ITEMID', ItsGrid.GetValue('grid1', row, 'ITEMID'));   // [추가] 를 누른 줄
        maria.AddParam('EQMCD', ItsGrid.GetValue('grid1', row, 'EQMCD'));

        maria.CallProc();

        if (maria.isError) {
            maria.ShowErrMsg();
            return;
        }

        ItsPop.Close('pop_ADDPLAN');

        ItsButton.EventSearch();
    })
}
/**********************************************************************************************************************************************************/
// 일자컬럼 설정
// 1. 밴드 명칭 설정
// 2. 컬럼 visible, readonly 설정
SET_BANDNAME = function () {
    var week = new Array("(일)", "(월)", "(화)", "(수)", "(목)", "(금)", "(토)");
    var SDATE = new Date(ItsDateRange.GetValueFrom('dateR'));
    var EDATE = new Date(ItsDateRange.GetValueTo('dateR'));
    // 2026-12-02 첫 일자컬럼(PLAN_1) = 조회시작일. 월이 달라도 시작일부터 하루씩 이어 붙임 (프로시저와 같은 기준)
    var firstDay = new Date(SDATE.getFullYear(), SDATE.getMonth(), SDATE.getDate());


    for (var i = 0; i < 31; i++) {
        var day = new Date(firstDay);
        day.setDate(day.getDate() + i);
        var daystring = new Date(day).format('MM/dd') + ' ' + week[day.getDay()];

        // 밴드 명칭 변경
        ItsGrid.Get('grid1').columnHeaders.setCellData(0, ItsGrid.$colIndex('grid1', 'PLAN_' + (i + 1) + '_DAY'), daystring);
        ItsGrid.Get('grid1').columnHeaders.setCellData(0, ItsGrid.$colIndex('grid1', 'PLAN_' + (i + 1) + '_NIGHT'), daystring);

        var isBetween = (day.toLocaleDateString('en-CA') >= SDATE.toLocaleDateString('en-CA') && day.toLocaleDateString('en-CA') <= EDATE.toLocaleDateString('en-CA'));
        // 2026-11-30 지난 일자, 2026-12-02 기준월이 아닌 일자는 읽기 전용 (저장도 안 됨)
        var isPast = IS_PAST_PLANDAY(i) || !IS_BASEMONTH_PLANDAY(i);

        // 일자컬럼 visible, readonly 설정
        //) : 조회일자 밖이면 visible = false
        //) : 근무시간 없는 날, 지난 일자(오늘 이전), 기준월이 아닌 일자면 readonly = true
        if (isBetween) {
            ItsGrid.Get('grid1').columns[ItsGrid.$colIndex('grid1', 'PLAN_' + (i + 1) + '_DAY')].visible = true;
            ItsGrid.Get('grid1').columns[ItsGrid.$colIndex('grid1', 'PLAN_' + (i + 1) + '_NIGHT')].visible = true;

            if (ItsGrid.Length('grid1') > 0) {
                var WORKTIME_DAY = ItsGrid.GetValue('grid1', 0, 'WORKTIME_' + (i + 1) + '_DAY');

                if (WORKTIME_DAY > 0 && !isPast) {
                    ItsGrid.SetReadOnly('grid1', 'PLAN_' + (i + 1) + '_DAY', false);
                    ItsGrid.SetColumnBackColor('grid1', 'PLAN_' + (i + 1) + '_DAY', 'white');
                }
                else {
                    ItsGrid.SetReadOnly('grid1', 'PLAN_' + (i + 1) + '_DAY', true);
                }

                var WORKTIME_NIGHT = ItsGrid.GetValue('grid1', 0, 'WORKTIME_' + (i + 1) + '_NIGHT');

                if (WORKTIME_NIGHT > 0 && !isPast) {
                    ItsGrid.SetReadOnly('grid1', 'PLAN_' + (i + 1) + '_NIGHT', false);
                    ItsGrid.SetColumnBackColor('grid1', 'PLAN_' + (i + 1) + '_NIGHT', 'white');
                }
                else {
                    ItsGrid.SetReadOnly('grid1', 'PLAN_' + (i + 1) + '_NIGHT', true);
                }

            }

        }
        else {
            ItsGrid.Get('grid1').columns[ItsGrid.$colIndex('grid1', 'PLAN_' + (i + 1) + '_DAY')].visible = false;
            ItsGrid.Get('grid1').columns[ItsGrid.$colIndex('grid1', 'PLAN_' + (i + 1) + '_NIGHT')].visible = false;
        };
    }

    ItsGrid.Get('grid1').refresh();
}

// 일자컬럼 순번 j 의 날짜 (2026-12-02 0 = 조회시작일, 전에는 조회월 1일)
PLANDAY = function (j) {
    var SDATE = new Date(ItsDateRange.GetValueFrom('dateR'));
    return new Date(SDATE.getFullYear(), SDATE.getMonth(), SDATE.getDate() + j);
}

// 2026-11-30 일자컬럼 순번 j 가 오늘보다 앞선 날짜인지 (오늘은 지난 일자 아님)
IS_PAST_PLANDAY = function (j) {
    return PLANDAY(j).toLocaleDateString('en-CA') < new Date().toLocaleDateString('en-CA');
}

// 2026-12-02 일자컬럼 순번 j 가 기준월 일자인지 (기준월 일자만 입력·저장)
IS_BASEMONTH_PLANDAY = function (j) {
    return PLANDAY(j).toLocaleDateString('en-CA').substr(0, 7) == ItsMonth.GetValue('month_BASEMONTH');
}

// 주간생산계획 합계 계산
SUM_WEEKPLAN = function (i) {
    var SUM = 0;

    var PLAN_1_DAY = (Number(ItsGrid.GetValue('grid1', i, 'PLAN_1_DAY')) && ItsGrid.Get('grid1').columns[ItsGrid.$colIndex('grid1', 'PLAN_1_DAY')].visible ? Number(ItsGrid.GetValue('grid1', i, 'PLAN_1_DAY')) : 0);
    var PLAN_2_DAY = (Number(ItsGrid.GetValue('grid1', i, 'PLAN_2_DAY')) && ItsGrid.Get('grid1').columns[ItsGrid.$colIndex('grid1', 'PLAN_2_DAY')].visible ? Number(ItsGrid.GetValue('grid1', i, 'PLAN_2_DAY')) : 0);
    var PLAN_3_DAY = (Number(ItsGrid.GetValue('grid1', i, 'PLAN_3_DAY')) && ItsGrid.Get('grid1').columns[ItsGrid.$colIndex('grid1', 'PLAN_3_DAY')].visible ? Number(ItsGrid.GetValue('grid1', i, 'PLAN_3_DAY')) : 0);
    var PLAN_4_DAY = (Number(ItsGrid.GetValue('grid1', i, 'PLAN_4_DAY')) && ItsGrid.Get('grid1').columns[ItsGrid.$colIndex('grid1', 'PLAN_4_DAY')].visible ? Number(ItsGrid.GetValue('grid1', i, 'PLAN_4_DAY')) : 0);
    var PLAN_5_DAY = (Number(ItsGrid.GetValue('grid1', i, 'PLAN_5_DAY')) && ItsGrid.Get('grid1').columns[ItsGrid.$colIndex('grid1', 'PLAN_5_DAY')].visible ? Number(ItsGrid.GetValue('grid1', i, 'PLAN_5_DAY')) : 0);
    var PLAN_6_DAY = (Number(ItsGrid.GetValue('grid1', i, 'PLAN_6_DAY')) && ItsGrid.Get('grid1').columns[ItsGrid.$colIndex('grid1', 'PLAN_6_DAY')].visible ? Number(ItsGrid.GetValue('grid1', i, 'PLAN_6_DAY')) : 0);
    var PLAN_7_DAY = (Number(ItsGrid.GetValue('grid1', i, 'PLAN_7_DAY')) && ItsGrid.Get('grid1').columns[ItsGrid.$colIndex('grid1', 'PLAN_7_DAY')].visible ? Number(ItsGrid.GetValue('grid1', i, 'PLAN_7_DAY')) : 0);
    var PLAN_8_DAY = (Number(ItsGrid.GetValue('grid1', i, 'PLAN_8_DAY')) && ItsGrid.Get('grid1').columns[ItsGrid.$colIndex('grid1', 'PLAN_8_DAY')].visible ? Number(ItsGrid.GetValue('grid1', i, 'PLAN_8_DAY')) : 0);
    var PLAN_9_DAY = (Number(ItsGrid.GetValue('grid1', i, 'PLAN_9_DAY')) && ItsGrid.Get('grid1').columns[ItsGrid.$colIndex('grid1', 'PLAN_9_DAY')].visible ? Number(ItsGrid.GetValue('grid1', i, 'PLAN_9_DAY')) : 0);
    var PLAN_10_DAY = (Number(ItsGrid.GetValue('grid1', i, 'PLAN_10_DAY')) && ItsGrid.Get('grid1').columns[ItsGrid.$colIndex('grid1', 'PLAN_10_DAY')].visible ? Number(ItsGrid.GetValue('grid1', i, 'PLAN_10_DAY')) : 0);

    var PLAN_11_DAY = (Number(ItsGrid.GetValue('grid1', i, 'PLAN_11_DAY')) && ItsGrid.Get('grid1').columns[ItsGrid.$colIndex('grid1', 'PLAN_11_DAY')].visible ? Number(ItsGrid.GetValue('grid1', i, 'PLAN_11_DAY')) : 0);
    var PLAN_12_DAY = (Number(ItsGrid.GetValue('grid1', i, 'PLAN_12_DAY')) && ItsGrid.Get('grid1').columns[ItsGrid.$colIndex('grid1', 'PLAN_12_DAY')].visible ? Number(ItsGrid.GetValue('grid1', i, 'PLAN_12_DAY')) : 0);
    var PLAN_13_DAY = (Number(ItsGrid.GetValue('grid1', i, 'PLAN_13_DAY')) && ItsGrid.Get('grid1').columns[ItsGrid.$colIndex('grid1', 'PLAN_13_DAY')].visible ? Number(ItsGrid.GetValue('grid1', i, 'PLAN_13_DAY')) : 0);
    var PLAN_14_DAY = (Number(ItsGrid.GetValue('grid1', i, 'PLAN_14_DAY')) && ItsGrid.Get('grid1').columns[ItsGrid.$colIndex('grid1', 'PLAN_14_DAY')].visible ? Number(ItsGrid.GetValue('grid1', i, 'PLAN_14_DAY')) : 0);
    var PLAN_15_DAY = (Number(ItsGrid.GetValue('grid1', i, 'PLAN_15_DAY')) && ItsGrid.Get('grid1').columns[ItsGrid.$colIndex('grid1', 'PLAN_15_DAY')].visible ? Number(ItsGrid.GetValue('grid1', i, 'PLAN_15_DAY')) : 0);
    var PLAN_16_DAY = (Number(ItsGrid.GetValue('grid1', i, 'PLAN_16_DAY')) && ItsGrid.Get('grid1').columns[ItsGrid.$colIndex('grid1', 'PLAN_16_DAY')].visible ? Number(ItsGrid.GetValue('grid1', i, 'PLAN_16_DAY')) : 0);
    var PLAN_17_DAY = (Number(ItsGrid.GetValue('grid1', i, 'PLAN_17_DAY')) && ItsGrid.Get('grid1').columns[ItsGrid.$colIndex('grid1', 'PLAN_17_DAY')].visible ? Number(ItsGrid.GetValue('grid1', i, 'PLAN_17_DAY')) : 0);
    var PLAN_18_DAY = (Number(ItsGrid.GetValue('grid1', i, 'PLAN_18_DAY')) && ItsGrid.Get('grid1').columns[ItsGrid.$colIndex('grid1', 'PLAN_18_DAY')].visible ? Number(ItsGrid.GetValue('grid1', i, 'PLAN_18_DAY')) : 0);
    var PLAN_19_DAY = (Number(ItsGrid.GetValue('grid1', i, 'PLAN_19_DAY')) && ItsGrid.Get('grid1').columns[ItsGrid.$colIndex('grid1', 'PLAN_19_DAY')].visible ? Number(ItsGrid.GetValue('grid1', i, 'PLAN_19_DAY')) : 0);
    var PLAN_20_DAY = (Number(ItsGrid.GetValue('grid1', i, 'PLAN_20_DAY')) && ItsGrid.Get('grid1').columns[ItsGrid.$colIndex('grid1', 'PLAN_20_DAY')].visible ? Number(ItsGrid.GetValue('grid1', i, 'PLAN_20_DAY')) : 0);

    var PLAN_21_DAY = (Number(ItsGrid.GetValue('grid1', i, 'PLAN_21_DAY')) && ItsGrid.Get('grid1').columns[ItsGrid.$colIndex('grid1', 'PLAN_21_DAY')].visible ? Number(ItsGrid.GetValue('grid1', i, 'PLAN_21_DAY')) : 0);
    var PLAN_22_DAY = (Number(ItsGrid.GetValue('grid1', i, 'PLAN_22_DAY')) && ItsGrid.Get('grid1').columns[ItsGrid.$colIndex('grid1', 'PLAN_22_DAY')].visible ? Number(ItsGrid.GetValue('grid1', i, 'PLAN_22_DAY')) : 0);
    var PLAN_23_DAY = (Number(ItsGrid.GetValue('grid1', i, 'PLAN_23_DAY')) && ItsGrid.Get('grid1').columns[ItsGrid.$colIndex('grid1', 'PLAN_23_DAY')].visible ? Number(ItsGrid.GetValue('grid1', i, 'PLAN_23_DAY')) : 0);
    var PLAN_24_DAY = (Number(ItsGrid.GetValue('grid1', i, 'PLAN_24_DAY')) && ItsGrid.Get('grid1').columns[ItsGrid.$colIndex('grid1', 'PLAN_24_DAY')].visible ? Number(ItsGrid.GetValue('grid1', i, 'PLAN_24_DAY')) : 0);
    var PLAN_25_DAY = (Number(ItsGrid.GetValue('grid1', i, 'PLAN_25_DAY')) && ItsGrid.Get('grid1').columns[ItsGrid.$colIndex('grid1', 'PLAN_25_DAY')].visible ? Number(ItsGrid.GetValue('grid1', i, 'PLAN_25_DAY')) : 0);
    var PLAN_26_DAY = (Number(ItsGrid.GetValue('grid1', i, 'PLAN_26_DAY')) && ItsGrid.Get('grid1').columns[ItsGrid.$colIndex('grid1', 'PLAN_26_DAY')].visible ? Number(ItsGrid.GetValue('grid1', i, 'PLAN_26_DAY')) : 0);
    var PLAN_27_DAY = (Number(ItsGrid.GetValue('grid1', i, 'PLAN_27_DAY')) && ItsGrid.Get('grid1').columns[ItsGrid.$colIndex('grid1', 'PLAN_27_DAY')].visible ? Number(ItsGrid.GetValue('grid1', i, 'PLAN_27_DAY')) : 0);
    var PLAN_28_DAY = (Number(ItsGrid.GetValue('grid1', i, 'PLAN_28_DAY')) && ItsGrid.Get('grid1').columns[ItsGrid.$colIndex('grid1', 'PLAN_28_DAY')].visible ? Number(ItsGrid.GetValue('grid1', i, 'PLAN_28_DAY')) : 0);
    var PLAN_29_DAY = (Number(ItsGrid.GetValue('grid1', i, 'PLAN_29_DAY')) && ItsGrid.Get('grid1').columns[ItsGrid.$colIndex('grid1', 'PLAN_29_DAY')].visible ? Number(ItsGrid.GetValue('grid1', i, 'PLAN_29_DAY')) : 0);
    var PLAN_30_DAY = (Number(ItsGrid.GetValue('grid1', i, 'PLAN_30_DAY')) && ItsGrid.Get('grid1').columns[ItsGrid.$colIndex('grid1', 'PLAN_30_DAY')].visible ? Number(ItsGrid.GetValue('grid1', i, 'PLAN_30_DAY')) : 0);
    var PLAN_31_DAY = (Number(ItsGrid.GetValue('grid1', i, 'PLAN_31_DAY')) && ItsGrid.Get('grid1').columns[ItsGrid.$colIndex('grid1', 'PLAN_31_DAY')].visible ? Number(ItsGrid.GetValue('grid1', i, 'PLAN_31_DAY')) : 0);

    var PLAN_1_NIGHT = (Number(ItsGrid.GetValue('grid1', i, 'PLAN_1_NIGHT')) && ItsGrid.Get('grid1').columns[ItsGrid.$colIndex('grid1', 'PLAN_1_NIGHT')].visible ? Number(ItsGrid.GetValue('grid1', i, 'PLAN_1_NIGHT')) : 0);
    var PLAN_2_NIGHT = (Number(ItsGrid.GetValue('grid1', i, 'PLAN_2_NIGHT')) && ItsGrid.Get('grid1').columns[ItsGrid.$colIndex('grid1', 'PLAN_2_NIGHT')].visible ? Number(ItsGrid.GetValue('grid1', i, 'PLAN_2_NIGHT')) : 0);
    var PLAN_3_NIGHT = (Number(ItsGrid.GetValue('grid1', i, 'PLAN_3_NIGHT')) && ItsGrid.Get('grid1').columns[ItsGrid.$colIndex('grid1', 'PLAN_3_NIGHT')].visible ? Number(ItsGrid.GetValue('grid1', i, 'PLAN_3_NIGHT')) : 0);
    var PLAN_4_NIGHT = (Number(ItsGrid.GetValue('grid1', i, 'PLAN_4_NIGHT')) && ItsGrid.Get('grid1').columns[ItsGrid.$colIndex('grid1', 'PLAN_4_NIGHT')].visible ? Number(ItsGrid.GetValue('grid1', i, 'PLAN_4_NIGHT')) : 0);
    var PLAN_5_NIGHT = (Number(ItsGrid.GetValue('grid1', i, 'PLAN_5_NIGHT')) && ItsGrid.Get('grid1').columns[ItsGrid.$colIndex('grid1', 'PLAN_5_NIGHT')].visible ? Number(ItsGrid.GetValue('grid1', i, 'PLAN_5_NIGHT')) : 0);
    var PLAN_6_NIGHT = (Number(ItsGrid.GetValue('grid1', i, 'PLAN_6_NIGHT')) && ItsGrid.Get('grid1').columns[ItsGrid.$colIndex('grid1', 'PLAN_6_NIGHT')].visible ? Number(ItsGrid.GetValue('grid1', i, 'PLAN_6_NIGHT')) : 0);
    var PLAN_7_NIGHT = (Number(ItsGrid.GetValue('grid1', i, 'PLAN_7_NIGHT')) && ItsGrid.Get('grid1').columns[ItsGrid.$colIndex('grid1', 'PLAN_7_NIGHT')].visible ? Number(ItsGrid.GetValue('grid1', i, 'PLAN_7_NIGHT')) : 0);
    var PLAN_8_NIGHT = (Number(ItsGrid.GetValue('grid1', i, 'PLAN_8_NIGHT')) && ItsGrid.Get('grid1').columns[ItsGrid.$colIndex('grid1', 'PLAN_8_NIGHT')].visible ? Number(ItsGrid.GetValue('grid1', i, 'PLAN_8_NIGHT')) : 0);
    var PLAN_9_NIGHT = (Number(ItsGrid.GetValue('grid1', i, 'PLAN_9_NIGHT')) && ItsGrid.Get('grid1').columns[ItsGrid.$colIndex('grid1', 'PLAN_9_NIGHT')].visible ? Number(ItsGrid.GetValue('grid1', i, 'PLAN_9_NIGHT')) : 0);
    var PLAN_10_NIGHT = (Number(ItsGrid.GetValue('grid1', i, 'PLAN_10_NIGHT')) && ItsGrid.Get('grid1').columns[ItsGrid.$colIndex('grid1', 'PLAN_10_NIGHT')].visible ? Number(ItsGrid.GetValue('grid1', i, 'PLAN_10_NIGHT')) : 0);

    var PLAN_11_NIGHT = (Number(ItsGrid.GetValue('grid1', i, 'PLAN_11_NIGHT')) && ItsGrid.Get('grid1').columns[ItsGrid.$colIndex('grid1', 'PLAN_11_NIGHT')].visible ? Number(ItsGrid.GetValue('grid1', i, 'PLAN_11_NIGHT')) : 0);
    var PLAN_12_NIGHT = (Number(ItsGrid.GetValue('grid1', i, 'PLAN_12_NIGHT')) && ItsGrid.Get('grid1').columns[ItsGrid.$colIndex('grid1', 'PLAN_12_NIGHT')].visible ? Number(ItsGrid.GetValue('grid1', i, 'PLAN_12_NIGHT')) : 0);
    var PLAN_13_NIGHT = (Number(ItsGrid.GetValue('grid1', i, 'PLAN_13_NIGHT')) && ItsGrid.Get('grid1').columns[ItsGrid.$colIndex('grid1', 'PLAN_13_NIGHT')].visible ? Number(ItsGrid.GetValue('grid1', i, 'PLAN_13_NIGHT')) : 0);
    var PLAN_14_NIGHT = (Number(ItsGrid.GetValue('grid1', i, 'PLAN_14_NIGHT')) && ItsGrid.Get('grid1').columns[ItsGrid.$colIndex('grid1', 'PLAN_14_NIGHT')].visible ? Number(ItsGrid.GetValue('grid1', i, 'PLAN_14_NIGHT')) : 0);
    var PLAN_15_NIGHT = (Number(ItsGrid.GetValue('grid1', i, 'PLAN_15_NIGHT')) && ItsGrid.Get('grid1').columns[ItsGrid.$colIndex('grid1', 'PLAN_15_NIGHT')].visible ? Number(ItsGrid.GetValue('grid1', i, 'PLAN_15_NIGHT')) : 0);
    var PLAN_16_NIGHT = (Number(ItsGrid.GetValue('grid1', i, 'PLAN_16_NIGHT')) && ItsGrid.Get('grid1').columns[ItsGrid.$colIndex('grid1', 'PLAN_16_NIGHT')].visible ? Number(ItsGrid.GetValue('grid1', i, 'PLAN_16_NIGHT')) : 0);
    var PLAN_17_NIGHT = (Number(ItsGrid.GetValue('grid1', i, 'PLAN_17_NIGHT')) && ItsGrid.Get('grid1').columns[ItsGrid.$colIndex('grid1', 'PLAN_17_NIGHT')].visible ? Number(ItsGrid.GetValue('grid1', i, 'PLAN_17_NIGHT')) : 0);
    var PLAN_18_NIGHT = (Number(ItsGrid.GetValue('grid1', i, 'PLAN_18_NIGHT')) && ItsGrid.Get('grid1').columns[ItsGrid.$colIndex('grid1', 'PLAN_18_NIGHT')].visible ? Number(ItsGrid.GetValue('grid1', i, 'PLAN_18_NIGHT')) : 0);
    var PLAN_19_NIGHT = (Number(ItsGrid.GetValue('grid1', i, 'PLAN_19_NIGHT')) && ItsGrid.Get('grid1').columns[ItsGrid.$colIndex('grid1', 'PLAN_19_NIGHT')].visible ? Number(ItsGrid.GetValue('grid1', i, 'PLAN_19_NIGHT')) : 0);
    var PLAN_20_NIGHT = (Number(ItsGrid.GetValue('grid1', i, 'PLAN_20_NIGHT')) && ItsGrid.Get('grid1').columns[ItsGrid.$colIndex('grid1', 'PLAN_20_NIGHT')].visible ? Number(ItsGrid.GetValue('grid1', i, 'PLAN_20_NIGHT')) : 0);

    var PLAN_21_NIGHT = (Number(ItsGrid.GetValue('grid1', i, 'PLAN_21_NIGHT')) && ItsGrid.Get('grid1').columns[ItsGrid.$colIndex('grid1', 'PLAN_21_NIGHT')].visible ? Number(ItsGrid.GetValue('grid1', i, 'PLAN_21_NIGHT')) : 0);
    var PLAN_22_NIGHT = (Number(ItsGrid.GetValue('grid1', i, 'PLAN_22_NIGHT')) && ItsGrid.Get('grid1').columns[ItsGrid.$colIndex('grid1', 'PLAN_22_NIGHT')].visible ? Number(ItsGrid.GetValue('grid1', i, 'PLAN_22_NIGHT')) : 0);
    var PLAN_23_NIGHT = (Number(ItsGrid.GetValue('grid1', i, 'PLAN_23_NIGHT')) && ItsGrid.Get('grid1').columns[ItsGrid.$colIndex('grid1', 'PLAN_23_NIGHT')].visible ? Number(ItsGrid.GetValue('grid1', i, 'PLAN_23_NIGHT')) : 0);
    var PLAN_24_NIGHT = (Number(ItsGrid.GetValue('grid1', i, 'PLAN_24_NIGHT')) && ItsGrid.Get('grid1').columns[ItsGrid.$colIndex('grid1', 'PLAN_24_NIGHT')].visible ? Number(ItsGrid.GetValue('grid1', i, 'PLAN_24_NIGHT')) : 0);
    var PLAN_25_NIGHT = (Number(ItsGrid.GetValue('grid1', i, 'PLAN_25_NIGHT')) && ItsGrid.Get('grid1').columns[ItsGrid.$colIndex('grid1', 'PLAN_25_NIGHT')].visible ? Number(ItsGrid.GetValue('grid1', i, 'PLAN_25_NIGHT')) : 0);
    var PLAN_26_NIGHT = (Number(ItsGrid.GetValue('grid1', i, 'PLAN_26_NIGHT')) && ItsGrid.Get('grid1').columns[ItsGrid.$colIndex('grid1', 'PLAN_26_NIGHT')].visible ? Number(ItsGrid.GetValue('grid1', i, 'PLAN_26_NIGHT')) : 0);
    var PLAN_27_NIGHT = (Number(ItsGrid.GetValue('grid1', i, 'PLAN_27_NIGHT')) && ItsGrid.Get('grid1').columns[ItsGrid.$colIndex('grid1', 'PLAN_27_NIGHT')].visible ? Number(ItsGrid.GetValue('grid1', i, 'PLAN_27_NIGHT')) : 0);
    var PLAN_28_NIGHT = (Number(ItsGrid.GetValue('grid1', i, 'PLAN_28_NIGHT')) && ItsGrid.Get('grid1').columns[ItsGrid.$colIndex('grid1', 'PLAN_28_NIGHT')].visible ? Number(ItsGrid.GetValue('grid1', i, 'PLAN_28_NIGHT')) : 0);
    var PLAN_29_NIGHT = (Number(ItsGrid.GetValue('grid1', i, 'PLAN_29_NIGHT')) && ItsGrid.Get('grid1').columns[ItsGrid.$colIndex('grid1', 'PLAN_29_NIGHT')].visible ? Number(ItsGrid.GetValue('grid1', i, 'PLAN_29_NIGHT')) : 0);
    var PLAN_30_NIGHT = (Number(ItsGrid.GetValue('grid1', i, 'PLAN_30_NIGHT')) && ItsGrid.Get('grid1').columns[ItsGrid.$colIndex('grid1', 'PLAN_30_NIGHT')].visible ? Number(ItsGrid.GetValue('grid1', i, 'PLAN_30_NIGHT')) : 0);
    var PLAN_31_NIGHT = (Number(ItsGrid.GetValue('grid1', i, 'PLAN_31_NIGHT')) && ItsGrid.Get('grid1').columns[ItsGrid.$colIndex('grid1', 'PLAN_31_NIGHT')].visible ? Number(ItsGrid.GetValue('grid1', i, 'PLAN_31_NIGHT')) : 0);

    SUM = PLAN_1_DAY + PLAN_2_DAY + PLAN_3_DAY + PLAN_4_DAY + PLAN_5_DAY + PLAN_6_DAY + PLAN_7_DAY + PLAN_8_DAY + PLAN_9_DAY + PLAN_10_DAY
        + PLAN_11_DAY + PLAN_12_DAY + PLAN_13_DAY + PLAN_14_DAY + PLAN_15_DAY + PLAN_16_DAY + PLAN_17_DAY + PLAN_18_DAY + PLAN_19_DAY + PLAN_20_DAY
        + PLAN_21_DAY + PLAN_22_DAY + PLAN_23_DAY + PLAN_24_DAY + PLAN_25_DAY + PLAN_26_DAY + PLAN_27_DAY + PLAN_28_DAY + PLAN_29_DAY + PLAN_30_DAY + PLAN_31_DAY
        + PLAN_1_NIGHT + PLAN_2_NIGHT + PLAN_3_NIGHT + PLAN_4_NIGHT + PLAN_5_NIGHT + PLAN_6_NIGHT + PLAN_7_NIGHT + PLAN_8_NIGHT + PLAN_9_NIGHT + PLAN_10_NIGHT
        + PLAN_11_NIGHT + PLAN_12_NIGHT + PLAN_13_NIGHT + PLAN_14_NIGHT + PLAN_15_NIGHT + PLAN_16_NIGHT + PLAN_17_NIGHT + PLAN_18_NIGHT + PLAN_19_NIGHT + PLAN_20_NIGHT
        + PLAN_21_NIGHT + PLAN_22_NIGHT + PLAN_23_NIGHT + PLAN_24_NIGHT + PLAN_25_NIGHT + PLAN_26_NIGHT + PLAN_27_NIGHT + PLAN_28_NIGHT + PLAN_29_NIGHT + PLAN_30_NIGHT + PLAN_31_NIGHT;

    ItsGrid.SetValue('grid1', i, 'SUM_PLAN', SUM);
}
/**********************************************************************************************************************************************************/
/* 인쇄 (2026-12-03): [인쇄] → 인쇄 항목 선택 팝업 (왼쪽 체크, 오른쪽 미리보기) → 팝업 [인쇄] 로 리포트(PRD1001.exe R02) 출력
   생산관리팀 주간 생산계획 엑셀 첫 시트 양식. 고른 항목 + 주간합계 + 조회기간 일자(주/야)만 칸으로 나옴
   리포트는 저장된 계획으로 나옴 (프로시저 LIST_WEEKPLAN). 고른 항목은 이 PC 에 기억 (처음엔 엑셀 양식 항목) */
var PRINT_COLS = [   // 리포트 칸 순서 (R02.Designer.cs 와 같음). dec = 소수 자리, num = 숫자
    { key: 'LINENM', label: '작업장' },
    { key: 'ITEMID', label: '품목ID' },
    { key: 'ITEMCD', label: '품목코드' },
    { key: 'ITEMNM', label: '품명' },
    { key: 'ITEMSPEC', label: '규격' },
    { key: 'PRCNM', label: '공정' },
    { key: 'EQMNM', label: '라인' },
    { key: 'CT', label: 'CT', num: true, dec: 1 },
    { key: 'EFFI', label: '효율', num: true, dec: 1 },
    { key: 'UPH', label: 'UPH', num: true, dec: 1 },
    { key: 'ONESQTY', label: '1S수량', num: true },
    { key: 'PLANQTY', label: '월생산계획수량', num: true },
    { key: 'GOODQTY', label: '월생산수량', num: true },
    { key: 'ADDSALQTY', label: '추가수주량', num: true },
    { key: 'ADDPLANQTY', label: '추가생산계획량', num: true },
    { key: 'LEFTPLANQTY', label: '월계획잔량', num: true }
];
var PRINT_COLS_DEFAULT = 'LINENM,ITEMCD,ITEMNM,PRCNM,EQMNM,CT,EFFI,UPH,ONESQTY,PLANQTY';   // 엑셀: 라인·품명·품번·공정·설비·CT·효율·UPH·1S수량·계획수량
var PRINT_COLS_STORE = 'PRD1001_R02_PRINTCOLS';
var PRINT_PREVIEW_MAX = 200;   // 미리보기는 앞쪽 이만큼만 (인쇄는 전부)

ItsButton.EventPrint = function () {
    if (ItsGrid.Length('grid1') == 0) {
        ItsMsg.Alert('먼저 조회하세요.');
        return;
    }

    var saved = PRINT_COLS_DEFAULT;
    try { saved = localStorage.getItem(PRINT_COLS_STORE) || PRINT_COLS_DEFAULT; } catch (e) { }
    var on = saved.split(',');
    $('.chk-printcol').each(function () { this.checked = on.indexOf(this.value) > -1; });

    DrawPrintPreview();
    ItsPop.Open('pop_PRINT');
};

/* 체크를 바꿀 때마다 기억하고 미리보기 다시 그림 */
$(document).on('change', '.chk-printcol', function () {
    try { localStorage.setItem(PRINT_COLS_STORE, GetPrintCols() || 'NONE'); } catch (e) { }
    DrawPrintPreview();
});

/* 고른 인쇄 항목 (쉼표 구분, 고정 항목 제외) */
function GetPrintCols() {
    var cols = [];
    $('.chk-printcol').each(function () { if (this.checked) cols.push(this.value); });
    return cols.join(',');
}

/* 인쇄할 일자 수 (조회시작일부터 종료일까지, 최대 31일. 리포트와 같은 기준) */
function PrintDayCount() {
    var SDATE = PLANDAY(0);
    var EDATE = new Date(ItsDateRange.GetValueTo('dateR'));
    var e = new Date(EDATE.getFullYear(), EDATE.getMonth(), EDATE.getDate());
    var n = Math.round((e - SDATE) / 86400000) + 1;
    return Math.max(1, Math.min(31, n));
}

/* 미리보기 표 그리기 (그리드 자료, 고른 항목 칸 + 주간합계 + 일자 주/야) */
function DrawPrintPreview() {
    var on = GetPrintCols().split(',');
    var show = PRINT_COLS.filter(function (c) { return on.indexOf(c.key) > -1; });
    var ndays = PrintDayCount();
    var week = ['(일)', '(월)', '(화)', '(수)', '(목)', '(금)', '(토)'];
    var esc = function (s) { return $('<div/>').text(s == undefined ? '' : s).html(); };
    var fmt = function (v, dec, zeroBlank) {
        var s = (v == undefined || v == null) ? '' : v.toString().trim();
        var n = parseFloat(s.replace(/,/g, ''));
        if (s == '' || isNaN(n) || !/^-?[\d,.]+$/.test(s)) return esc(s);   // 빈칸·'계획정지'
        if (zeroBlank && n == 0) return '';
        return n.toLocaleString(undefined, { minimumFractionDigits: dec || 0, maximumFractionDigits: dec || 0 });
    };

    var th = 'border:1px solid #999; background:#d9d9d9; padding:2px 4px; white-space:nowrap; font-weight:normal;';
    var td = 'border:1px solid #bbb; padding:2px 4px; white-space:nowrap;';

    // 머리글 1줄: 항목·주간합계(두 줄 합침) + 일자(주/야 합침), 2줄: 주/야
    var h = '<table style="border-collapse:collapse; font-size:11px;"><tr>';
    show.forEach(function (c) { h += '<th rowspan="2" style="' + th + '">' + c.label + '</th>'; });
    h += '<th rowspan="2" style="' + th + '">주간합계</th>';
    for (var j = 0; j < ndays; j++) {
        var d = PLANDAY(j);
        var color = d.getDay() == 0 ? 'color:#d00;' : d.getDay() == 6 ? 'color:#00d;' : '';
        h += '<th colspan="2" style="' + th + color + '">' + d.format('MM/dd') + ' ' + week[d.getDay()] + '</th>';
    }
    h += '</tr><tr>';
    for (var j = 0; j < ndays; j++) h += '<th style="' + th + '">주</th><th style="' + th + '">야</th>';
    h += '</tr>';

    var len = ItsGrid.Length('grid1');
    for (var i = 0; i < Math.min(len, PRINT_PREVIEW_MAX); i++) {
        var r = ItsGrid.GetRowData('grid1', i);
        h += '<tr>';
        show.forEach(function (c) {
            h += c.num ? '<td style="' + td + 'text-align:right;">' + fmt(r[c.key], c.dec, false) + '</td>'
                       : '<td style="' + td + '">' + esc(r[c.key]) + '</td>';
        });
        h += '<td style="' + td + 'text-align:right; font-weight:bold;">' + fmt(r.SUM_PLAN, 0, false) + '</td>';
        for (var j = 1; j <= ndays; j++) {
            h += '<td style="' + td + 'text-align:right;">' + fmt(r['PLAN_' + j + '_DAY'], 0, true) + '</td>'
               + '<td style="' + td + 'text-align:right;">' + fmt(r['PLAN_' + j + '_NIGHT'], 0, true) + '</td>';
        }
        h += '</tr>';
    }
    h += '</table>';

    $('#printPreview').html(h);
    $('#printPreviewInfo').text('인쇄 미리보기: ' + len + '줄'
        + (len > PRINT_PREVIEW_MAX ? ' (앞 ' + PRINT_PREVIEW_MAX + '줄만 표시, 인쇄는 전부)' : '')
        + ' · A4 가로 · 인쇄는 저장된 계획으로 나옵니다 (고친 뒤 저장하지 않은 값은 안 나옴)');
}

/* 팝업 [인쇄]: 화면 조회조건 + 고른 항목으로 리포트 출력 (뷰어 팝업 없이 CallPop) */
ItsButton.Event('btn_PRINT_GO').onClick = function () {
    var go = function () {
        var rpt = new ItsXtraRpt('PRD1001_R02');
        rpt.AddParam('SDATE', ItsDateRange.GetValueFrom('dateR'));
        rpt.AddParam('EDATE', ItsDateRange.GetValueTo('dateR'));
        rpt.AddParam('BASEMONTH', ItsMonth.GetValue('month_BASEMONTH'));
        rpt.AddParam('FACTORYCD', ItsCombo.GetValue('sdiv1_cmb_FACTORYCD'));
        rpt.AddParam('ITEMID', ItsFind.GetValue('sdiv1_find_ITEMID'));
        rpt.AddParam('PRINTCOLS', GetPrintCols() || 'NONE');   // 하나도 안 고르면 NONE (빈값이면 리포트가 전부로 봄)
        rpt.CallPop();
        if (rpt.isError) {
            ItsMsg.Alert(rpt.errMessage);
            return;
        }
        ItsPop.Close('pop_PRINT');
    };

    // 체크한 줄 = 고치고 아직 저장하지 않았을 수 있는 줄
    var checked = false;
    for (var i = 0; i < ItsGrid.Length('grid1'); i++) {
        if (ItsGrid.IsChecked('grid1', i)) { checked = true; break; }
    }
    if (checked) {
        ItsMsg.Confirm('체크한 줄이 있습니다.\n인쇄는 저장된 계획으로 나오므로, 고친 값은 [저장] 한 뒤 인쇄하세요.\n그래도 인쇄하시겠습니까?', go);
        return;
    }
    go();
};

ItsButton.Event('btn_PRINT_CLOSE').onClick = function () {
    ItsPop.Close('pop_PRINT');
};
/**********************************************************************************************************************************************************/