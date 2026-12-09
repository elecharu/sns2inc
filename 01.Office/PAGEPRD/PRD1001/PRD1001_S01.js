/* PRD1001_S01: 생산관리 ▶ 주간생산계획조회 (2026-12-09) */
/* 주간생산계획등록(PRD1001_R02, 생산관리팀 전용)에서 저장한 계획을 타부서가 조회만 한다.
   등록화면과 같은 모양에서 품목ID·CT·UPH·월생산계획수량·월생산수량·추가수주량·추가생산계획·추가버튼·월계획잔량·체크박스를 뺐다 */

/// <reference path="../../Script/reference.js" />

/* 페이지 접근 시 수행 */
ItsPage.Load = function () {

    var columns = [
        column.create('작업장', 'LINENM', { width: 70, align: 'center' }),
        column.create('품목코드', 'ITEMCD', { width: 150 }),
        column.create('품명', 'ITEMNM', { width: 220 }),
        column.create('규격', 'ITEMSPEC', { width: 200 }),
        column.create('공정', 'PRCNM', { width: 100, align: 'center' }),
        column.create('라인', 'EQMNM', { width: 100, align: 'center' }),
        column.create('효율', 'EFFI', { width: 70, columnType: enumColumnTypes.number, decimalPrecision: 1 }),
        column.create('1S수량', 'ONESQTY', { width: 70, columnType: enumColumnTypes.number, decimalPrecision: 0 }),

        column.band('', {}, [
            column.create('주간합계', 'SUM_PLAN', { width: 80, columnType: enumColumnTypes.number, decimalPrecision: 0, backColor: enumColor.yellowLight2 }),
        ]),
    ];

    // 1~31일 (밴드 이름은 조회할 때 'MM/dd (요일)' 로 바꾼다. 일자 칸에는 수량 또는 '계획정지')
    for (var d = 1; d <= 31; d++) {
        columns.push(column.band(d + '일', {}, [
            column.create('주', 'PLAN_' + d + '_DAY', { width: 60, align: 'center' }),
            column.create('야', 'PLAN_' + d + '_NIGHT', { width: 60, align: 'center' }),
        ]));
    }
    columns.push(column.split());

    ItsGrid.Create('grid1', { isCheckBoxGrid: false, isSubTotalGrid: false }, columns);

    // 작업장 ~ 1S수량 까지 고정 (좌우 스크롤해도 보임)
    var $grid = ItsGrid.Get('grid1');
    $grid.frozenColumns = $grid.getColumn('ONESQTY').index + 1;

    // 품목 find 는 2공장 품목만
    ItsFind.SetRef03('sdiv1_find_ITEMID', '07');
};
/**********************************************************************************************************************************************************/
/* 작업장 변경: 공정 목록을 작업장 기준으로, 라인 find 도 작업장 기준으로 (고른 공정·라인은 지움) */
ItsCombo.Event('cmb_LINECD').onChanged = function (value) {
    ItsCombo.SetRef01('cmb_PRCCD', value);
    ItsCombo.SetValueByIndex('cmb_PRCCD', 0);
    ItsFind.SetRef01('find_EQMCD', value);
    ItsFind.SetRef02('find_EQMCD', '');
    ItsFind.SetValue('find_EQMCD', '', false);
};

/* 공정 변경: 라인 find 를 작업장·공정 기준으로 (고른 라인은 지움) */
ItsCombo.Event('cmb_PRCCD').onChanged = function (value) {
    ItsFind.SetRef02('find_EQMCD', value);
    ItsFind.SetValue('find_EQMCD', '', false);
};
/**********************************************************************************************************************************************************/
/* 조회 */
ItsButton.EventSearch = function () {
    ItsGrid.Clear('grid1');

    var maria = new ItsMaria('PRD1001_S01', 'LIST_WEEKPLAN');
    maria.AddPanel('sdiv1');
    maria.CallProc();

    if (maria.isError) {
        maria.ShowErrMsg();
        return;
    }

    ItsGrid.SetStore('grid1', maria.store);

    SET_BANDNAME();

    // 2026-12-09 컬럼너비를 내용에 맞춤. 일자 주/야 칸은 비어 있으면 너무 좁아져 날짜 머리글이 잘리므로 최소 40px
    var $grid = ItsGrid.Get('grid1');
    $grid.autoSizeColumns();
    for (var i = 0; i < $grid.columns.length; i++) {
        var col = $grid.columns[i];
        if (/^PLAN_\d+_(DAY|NIGHT)$/.test(col.binding) && col.width < 40) {
            col.width = 40;
        }
    }

    ItsMsg.Toast(ItsMsg.CommonMsg.SearchComplete(maria.store.Length()));
};
/**********************************************************************************************************************************************************/
/* 일자컬럼: 밴드 이름 'MM/dd (요일)', 조회기간 밖은 숨김 (PLAN_1 = 조회시작일, PRD1001_R02 와 같은 기준) */
SET_BANDNAME = function () {
    var week = new Array("(일)", "(월)", "(화)", "(수)", "(목)", "(금)", "(토)");
    var SDATE = new Date(ItsDateRange.GetValueFrom('dateR'));
    var EDATE = new Date(ItsDateRange.GetValueTo('dateR'));
    var firstDay = new Date(SDATE.getFullYear(), SDATE.getMonth(), SDATE.getDate());
    var lastDay = EDATE.toLocaleDateString('en-CA');
    var $grid = ItsGrid.Get('grid1');

    for (var i = 0; i < 31; i++) {
        var day = new Date(firstDay);
        day.setDate(day.getDate() + i);
        var daystring = day.format('MM/dd') + ' ' + week[day.getDay()];
        var isBetween = day.toLocaleDateString('en-CA') <= lastDay;
        var fields = ['PLAN_' + (i + 1) + '_DAY', 'PLAN_' + (i + 1) + '_NIGHT'];

        for (var j = 0; j < fields.length; j++) {
            var colIndex = ItsGrid.$colIndex('grid1', fields[j]);
            $grid.columnHeaders.setCellData(0, colIndex, daystring);
            $grid.columns[colIndex].visible = isBetween;
        }
    }

    $grid.refresh();
};
