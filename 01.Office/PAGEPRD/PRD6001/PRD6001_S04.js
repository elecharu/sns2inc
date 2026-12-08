/// <reference path="../../Script/reference.js" />

// 2026-12-08 설비 일상점검 결과 조회: 기간 안의 모든 설비 일상점검을 점검 1회 × 점검항목 = 1줄로 (프로시저 PRD6001_S04 LIST)

/* 페이지 로드 */
ItsPage.Load = function () {
    // 같은 점검(CHKRSTKEY)의 줄은 점검·설비 정보 칸을 셀병합 (allowMerging: true 인 열)
    ItsGrid.Create('grid1', { isCheckBoxGrid: false, isSubTotalGrid: false, allowMerging: 'Cells' }, [
        column.create('점검일자', 'BASEDATE', { width: 90, align: 'center', allowMerging: true }),
        column.create('점검시각', 'CHKTIME', { width: 70, align: 'center', allowMerging: true }),
        column.create('근무조', 'DNTPNM', { width: 60, align: 'center', allowMerging: true }),
        column.create('작업장', 'LINENM', { width: 90, align: 'center', allowMerging: true }),
        column.create('공정', 'EQMTPNM', { width: 70, align: 'center', allowMerging: true }),
        column.create('라인', 'EQMGROUP1NM', { width: 70, align: 'center', allowMerging: true }),
        column.create('설비코드', 'FANO', { width: 90, align: 'center', allowMerging: true }),
        column.create('설비명', 'EQMNM', { width: 160, allowMerging: true }),
        column.create('점검명', 'CHKKNDNM', { width: 200 }),
        column.create('점검항목', 'CHKLOCNM', { width: 100, align: 'center' }),
        column.create('점검방법', 'CHKMTHNM', { width: 80, align: 'center' }),
        column.create('점검기준', 'CHKSTD', { width: 130 }),
        column.create('점검값', 'CHKVALUE', { width: 80, align: 'center' }),
        column.create('판정', 'JUDGENM', { width: 50, align: 'center' }),
        column.create('비고', 'ITEMREMARK', { width: 120 }),
        column.create('점검자', 'EMPNM', { width: 80, align: 'center', allowMerging: true }),
        column.create('문제점', 'PROBLEM', { width: 150, allowMerging: true }),
        column.create('조치', 'SOLUTION', { width: 150, allowMerging: true }),
        column.create('REV', 'REVNM', { width: 60, align: 'center', allowMerging: true }),
        column.create('점검키', 'CHKRSTKEY', { width: 100, hidden: true }),
        column.split()
    ]);

    ItsGrid.Get('grid1').mergeManager.getMergedRange = function (panel, r, c, clip) {
        if (panel.cellType != 1 || !panel.columns[c].allowMerging) return null;   // 1 = 데이터 셀
        var same = function (i) {
            var a = panel.rows[i].dataItem, b = panel.rows[r].dataItem;
            return a && b && a.CHKRSTKEY != undefined && a.CHKRSTKEY == b.CHKRSTKEY;
        };
        var rng = new wijmo.grid.CellRange(r, c);
        while (rng.row > 0 && same(rng.row - 1)) rng.row--;
        while (rng.row2 < panel.rows.length - 1 && same(rng.row2 + 1)) rng.row2++;
        return (rng.row == rng.row2) ? null : rng;
    };

    ItsDateRange.SetInitValueFrom('dateR_BASEDATE', ItsHelper.GetYearMonth() + '-01');
};

/* 작업장 변경: 공정·라인 콤보와 설비 찾기를 그 작업장 기준으로 (PRD6001_S01 과 같음) */
ItsCombo.Event('cmb_LINECD').onChanged = function (value, oldValue) {
    ItsCombo.SetRef01('cmb_EQMTP', ItsCombo.GetValue('cmb_LINECD'));
    ItsCombo.SetValue('cmb_EQMTP', '', false);

    ItsCombo.SetRef01('cmb_EQMGROUP1', ItsCombo.GetValue('cmb_LINECD'), false);
    ItsCombo.SetRef02('cmb_EQMGROUP1', '');
    ItsCombo.SetValue('cmb_EQMGROUP1', '', false);

    // 설비 찾기 (DC_FIND EQMCD: REF05 작업장, REF01 공정, REF02 라인)
    ItsFind.SetRef05('find_EQMCD', ItsCombo.GetValue('cmb_LINECD'));
    ItsFind.SetRef01('find_EQMCD', '');
    ItsFind.SetRef02('find_EQMCD', '');
    ItsFind.SetValue('find_EQMCD', '');
};

/* 공정 변경: 라인 콤보와 설비 찾기를 그 공정 기준으로 */
ItsCombo.Event('cmb_EQMTP').onChanged = function (value, oldValue) {
    ItsCombo.SetRef02('cmb_EQMGROUP1', ItsCombo.GetValue('cmb_EQMTP'));
    ItsCombo.SetValue('cmb_EQMGROUP1', '', false);

    ItsFind.SetRef01('find_EQMCD', ItsCombo.GetValue('cmb_EQMTP'));
    ItsFind.SetRef02('find_EQMCD', '');
    ItsFind.SetValue('find_EQMCD', '');
};

/* 라인 변경: 설비 찾기를 그 라인 기준으로 */
ItsCombo.Event('cmb_EQMGROUP1').onChanged = function (value, oldValue) {
    ItsFind.SetRef02('find_EQMCD', ItsCombo.GetValue('cmb_EQMGROUP1'));
    ItsFind.SetValue('find_EQMCD', '');
};

/* 조회 */
ItsButton.EventSearch = function () {
    ItsGrid.Clear('grid1');

    var maria = new ItsMaria('PRD6001_S04', 'LIST');
    maria.AddPanel('sdiv1');
    maria.CallProc();
    if (maria.isError) {
        maria.ShowErrMsg();
        return;
    }

    var grid = ItsGrid.Get('grid1');
    ItsGrid.SetStore('grid1', maria.store);
    grid.autoSizeColumns();
    ItsMsg.Toast(ItsMsg.CommonMsg.SearchComplete(maria.store.Length()));

    // NG 줄은 점검값·판정을 빨간 글자로. SetCellForeColor 가 호출마다 다시 그리므로 묶어서 한 번에
    grid.deferUpdate(function () {
        for (var r = 0; r < ItsGrid.Length('grid1'); r++) {
            if (ItsGrid.GetValue('grid1', r, 'JUDGENM') == 'NG') {
                ItsGrid.SetCellForeColor('grid1', r, 'CHKVALUE', '#FF0000');
                ItsGrid.SetCellForeColor('grid1', r, 'JUDGENM', '#FF0000');
            }
        }
    });
};
