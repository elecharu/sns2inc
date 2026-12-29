/// <reference path="../../Script/reference.js" />

// 2026-12-29 자주검사 측정 진행 여부: 생산작업이 있는 라인 × 작업일 = 1줄, 자주검사 측정 0건이면 '미측정' (프로시저가 분홍 줄로 내려줌)

/* 페이지 로드 */
ItsPage.Load = function () {
    ItsGrid.Create('grid_PROGRESS', { isCheckBoxGrid: false, isSubTotalGrid: false }, [
        column.create('작업일', 'WORKDATE', { width: 90, align: 'center' }),
        column.create('작업장', 'LINENM', { width: 100, align: 'center' }),
        column.create('공정', 'PRCNM', { width: 90, align: 'center' }),
        column.create('라인', 'EQMNM', { width: 130 }),
        column.create('진행', 'STATUSNM', { width: 70, align: 'center' }),
        column.create('작업 수', 'WORKCNT', { width: 60, align: 'right' }),
        column.create('작업 품목', 'ITEMLIST', { width: 220 }),
        column.create('작업 시작', 'WORKSTIME', { width: 70, align: 'center' }),
        column.create('작업 종료', 'WORKETIME', { width: 70, align: 'center' }),
        column.create('측정 횟수', 'TQMCNT', { width: 70, align: 'right' }),
        column.create('주간', 'DAYCNT', { width: 50, align: 'right' }),
        column.create('야간', 'NIGHTCNT', { width: 50, align: 'right' }),
        column.create('마지막 측정', 'LASTTIME', { width: 80, align: 'center' }),
        column.create('불합격', 'NGCNT', { width: 60, align: 'right' }),
        column.split()
    ]);

    ItsDateRange.SetInitValueFrom('dateR_WORKDATE', ItsHelper.GetYearMonthDay());
    ItsDateRange.SetInitValueTo('dateR_WORKDATE', ItsHelper.GetYearMonthDay());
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
    ItsGrid.Clear('grid_PROGRESS');

    var maria = new ItsMaria('PRD5001_S03', 'LIST');
    maria.AddPanel('sdiv1');
    maria.CallProc();
    if (maria.isError) {
        maria.ShowErrMsg();
        return;
    }

    ItsGrid.SetStore('grid_PROGRESS', maria.store);

    var notYet = 0;
    for (var i = 0; i < ItsGrid.Length('grid_PROGRESS'); i++) {
        if (ItsGrid.GetValue('grid_PROGRESS', i, 'STATUSNM') == '미측정') {
            notYet++;
        }
    }
    ItsMsg.Toast('작업 라인 ' + ItsGrid.Length('grid_PROGRESS') + '건 중 미측정 ' + notYet + '건');
};