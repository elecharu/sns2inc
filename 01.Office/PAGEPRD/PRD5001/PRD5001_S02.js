/// <reference path="../../Script/reference.js" />

var X_MAX = 30;   // 시료 열 수 (프로시저 PRD5001_S02 LIST 의 X01~X30 과 같게)

/* 페이지 로드 */
ItsPage.Load = function () {
    // 검사 1회 × 검사항목 = 1줄 (L/R 유무 항목은 L·R 두 줄). 시료 검사값은 X1~Xn 열
    // L·R 두 줄은 검사·항목 정보 칸을 셀병합 (allowMerging: true 인 열, 같은 ROWGRP 끼리)
    var columns = [
        column.create('검사일자', 'TQMDATE', { width: 90, align: 'center', allowMerging: true }),
        column.create('검사시각', 'TQMTIME', { width: 70, align: 'center', allowMerging: true }),
        column.create('주야', 'DNTPNM', { width: 50, align: 'center', allowMerging: true }),
        column.create('작업장', 'LINENM', { width: 100, align: 'center', allowMerging: true }),
        column.create('라인', 'EQMNM', { width: 100, align: 'center', allowMerging: true }),
        column.create('공정', 'PRCNM', { width: 80, align: 'center', allowMerging: true }),
        column.create('품목코드', 'ITEMCD', { width: 120, allowMerging: true }),
        column.create('품명', 'ITEMNM', { width: 180, allowMerging: true }),
        column.create('규격', 'ITEMSPEC', { width: 100, allowMerging: true }),
        column.create('세부공정', 'PRCDETAILNM', { width: 80, align: 'center', allowMerging: true }),
        column.create('검사항목', 'STDNM', { width: 110, allowMerging: true }),
        column.create('세부항목', 'STDPART', { width: 90, align: 'center', allowMerging: true }),
        column.create('검사규격', 'STDJUDGE', { width: 150, allowMerging: true }),
        column.create('검사게이지', 'STDMACHINENM', { width: 100, align: 'center', allowMerging: true }),
        column.create('L/R', 'LRSIDE', { width: 40, align: 'center' })
    ];
    for (var i = 1; i <= X_MAX; i++) {
        columns.push(column.create('X' + i, 'X' + (i < 10 ? '0' : '') + i, { width: 70, align: 'center', hidden: true }));
    }
    columns.push(column.create('판정', 'JUDGENM', { width: 50, align: 'center', allowMerging: true }));
    columns.push(column.create('검사자', 'EMPNM', { width: 80, align: 'center', allowMerging: true }));
    columns.push(column.create('리비전', 'REVNUM', { width: 60, align: 'center', allowMerging: true }));
    columns.push(column.create('검사구분', 'STDCHKTP', { width: 60, hidden: true }));
    columns.push(column.create('점검구분', 'STDINPUTTP', { width: 60, hidden: true }));   // 2026-12-17 01 숫자 / 02 OK/NG (빨간 글자 규칙)
    columns.push(column.create('묶음', 'ROWGRP', { width: 60, hidden: true }));
    columns.push(column.split());
    ItsGrid.Create('grid_TQMRST', { isCheckBoxGrid: false, isSubTotalGrid: false, allowMerging: 'Cells' }, columns);

    // 셀병합: 같은 검사·항목(ROWGRP)의 L·R 줄만 합친다. 프로시저가 두 줄 모두 값을 주므로 엑셀로 내려받아도 칸이 비지 않는다
    ItsGrid.Get('grid_TQMRST').mergeManager.getMergedRange = function (panel, r, c, clip) {
        if (panel.cellType != 1 || !panel.columns[c].allowMerging) return null;   // 1 = 데이터 셀
        var same = function (i) {
            var a = panel.rows[i].dataItem, b = panel.rows[r].dataItem;
            return a && b && a.ROWGRP != undefined && a.ROWGRP == b.ROWGRP;
        };
        var rng = new wijmo.grid.CellRange(r, c);
        while (rng.row > 0 && same(rng.row - 1)) rng.row--;
        while (rng.row2 < panel.rows.length - 1 && same(rng.row2 + 1)) rng.row2++;
        return (rng.row == rng.row2) ? null : rng;
    };

    ItsDateRange.SetInitValueFrom('dateR_TQMDATE', ItsHelper.GetYearMonth() + '-01');
    ItsCombo.SetValue('cmb_FACTORYCD', '07');   // 공장 기본값 (onChanged 로 품목 find 법인·공장도 들어감)
};

/* 공장이 정해지면 품목 find 에 법인(REF01)·공장(REF03) 넣기. 법인코드는 공장 콤보 목록 줄의 REF01(DC_COMBO FACTORYCD) */
ItsCombo.Event('cmb_FACTORYCD').onChanged = function (value) {
    var companycd = $('#cmb_FACTORYCD').siblings('ul').children('li').filter('[data-value="' + value + '"]').attr('data-ref01');
    if (companycd == undefined || companycd == 'undefined') companycd = '';
    ItsFind.SetRef01('find_ITEMID', companycd);
    ItsFind.SetRef03('find_ITEMID', value);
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

/* 조회 */
ItsButton.EventSearch = function () {
    ItsGrid.Clear('grid_TQMRST');

    var maria = new ItsMaria('PRD5001_S02', 'LIST');
    maria.AddPanel('sdiv1');
    maria.CallProc();
    if (maria.isError) {
        maria.ShowErrMsg();
        return;
    }

    // 시료 열은 조회 결과 중 가장 많은 시료 수까지만 보인다 (최소 1)
    var xCount = 1;
    maria.store.data.forEach(function (row) {
        var n = parseInt(row.SAMPLECNT, 10);
        if (!isNaN(n) && n > xCount) xCount = n;
    });
    if (xCount > X_MAX) xCount = X_MAX;

    var grid = ItsGrid.Get('grid_TQMRST');
    for (var i = 1; i <= X_MAX; i++) {
        var field = 'X' + (i < 10 ? '0' : '') + i;
        grid.columns[ItsGrid.$colIndex('grid_TQMRST', field)].visible = i <= xCount;
    }

    ItsGrid.SetStore('grid_TQMRST', maria.store);
    grid.autoSizeColumns();
    ItsMsg.Toast(ItsMsg.CommonMsg.SearchComplete(maria.store.Length()));

    // 빨간 글자 (PRD5001_S01 과 같은 규칙): 점검구분 숫자(STDINPUTTP 01, 2026-12-17 전: 검사방법 측정 02) 항목이 불합격이면 그 줄 값 전체, OK/NG 는 NG 칸만. 판정 NG 도 빨강
    // SetCellForeColor 가 호출마다 다시 그리므로 묶어서 한 번에
    grid.deferUpdate(function () {
        for (var r = 0; r < ItsGrid.Length('grid_TQMRST'); r++) {
            var ng = ItsGrid.GetValue('grid_TQMRST', r, 'JUDGENM') == 'NG';
            if (!ng) continue;
            ItsGrid.SetCellForeColor('grid_TQMRST', r, 'JUDGENM', '#FF0000');
            var measure = ItsGrid.GetValue('grid_TQMRST', r, 'STDINPUTTP') == '01';
            for (var k = 1; k <= xCount; k++) {
                var xf = 'X' + (k < 10 ? '0' : '') + k;
                var v = ItsHelper.ToString(ItsGrid.GetValue('grid_TQMRST', r, xf)).trim();
                if (v == '') continue;
                if (measure || v.toUpperCase() == 'NG') {
                    ItsGrid.SetCellForeColor('grid_TQMRST', r, xf, '#FF0000');
                }
            }
        }
    });
};
