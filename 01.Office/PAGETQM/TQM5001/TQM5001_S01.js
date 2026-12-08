/* TQM5001_S01: 품질관리 ▶ 자동검사기 ▷ 자동검사기 결과조회 */
/* 2026-12-08 신정수 자동검사기 프로그램(AUTOTEST.exe)이 검사기 PC 의 결과파일에서 옮겨 저장한 측정결과(TQMAUTOTEST)를 조회한다.
   검사 1건 한 줄, 종합판정 NG 줄은 배경색. 측정 포인트는 32개까지 있지만 조회 결과에 값이 없는 포인트 열은 숨긴다. */

/// <reference path="../../Script/reference.js" />

/* 페이지 로드 시 수행 */
ItsPage.Load = function () {

    var columns = [
        column.create('검사시간', 'DATENOW', { width: 140, align: 'center' }),
        column.create('작업장', 'LINENM', { width: 80, align: 'center' }),
        column.create('공정', 'PRCNM', { width: 90, align: 'center' }),
        column.create('라인', 'EQMNM', { width: 110, align: 'center' }),
        column.create('품목코드', 'ITEMCD', { width: 90, align: 'center' }),
        column.create('품명', 'ITEMNM', { width: 150 }),
        column.create('규격', 'ITEMSPEC', { width: 90 }),
        column.create('종합판정', 'TOTAL_NG', { width: 65, align: 'center' })
    ];
    // 측정 포인트 32개 (측정값·판정)
    for (var i = 1; i <= 32; i++) {
        var no = (i < 10 ? '0' : '') + i;
        columns.push(column.create('측정' + no, 'CP' + no, { width: 70, align: 'right' }));
        columns.push(column.create('판정' + no, 'CP' + no + '_N', { width: 50, align: 'center' }));
    }
    columns.push(column.create('시리얼', 'SERIAL_CODE', { width: 100 }));
    columns.push(column.create('검사기 계정', 'WORKER', { width: 80, align: 'center' }));
    columns.push(column.create('검사기 메시지', 'CHECK_M', { width: 120 }));
    columns.push(column.create('원본파일', 'FILENM', { width: 170 }));
    columns.push(column.create('원본ID', 'SRCKEY', { width: 60, align: 'right' }));
    columns.push(column.create('저장시간', 'RTIME', { width: 140, align: 'center' }));
    columns.push(column.create('자동검사키', 'AUTOTESTKEY', { width: 80, hidden: true }));
    columns.push(column.split());

    ItsGrid.Create('grid1', {}, columns);

    ItsDateRange.SetInitValueFrom('dr_DATE', ItsHelper.GetYearMonthDay());   // 라인 1개가 하루 약 2천 건이라 기본은 오늘 하루
    ItsDateRange.SetInitValueTo('dr_DATE', ItsHelper.GetYearMonthDay());
};

/* 작업장 → 공정 → 라인 거르기 */
ItsCombo.Event('cmb_LINECD').onChanged = function () {
    ItsCombo.SetRef01('cmb_PRCCD', ItsCombo.GetValue('cmb_LINECD'));
    ItsCombo.SetValue('cmb_PRCCD', '', false);

    ItsCombo.SetRef01('cmb_EQMCD', ItsCombo.GetValue('cmb_LINECD'), false);
    ItsCombo.SetRef02('cmb_EQMCD', '');
    ItsCombo.SetValue('cmb_EQMCD', '', false);
};

ItsCombo.Event('cmb_PRCCD').onChanged = function () {
    ItsCombo.SetRef02('cmb_EQMCD', ItsCombo.GetValue('cmb_PRCCD'));
    ItsCombo.SetValue('cmb_EQMCD', '', false);
};

/* 조회 */
ItsButton.EventSearch = function () {
    var maria = new ItsMaria('TQM5001_S01', 'LIST');
    maria.AddPanel('sdiv1');
    maria.CallProc();
    if (maria.isError) {
        maria.ShowErrMsg();
        return;
    }
    ItsGrid.SetStore('grid1', maria.store);

    // 값이 하나도 없는 측정 포인트 열은 숨김 (검사기마다 쓰는 포인트 수가 다름, 지금은 7개)
    var grid = ItsGrid.Get('grid1');
    var len = ItsGrid.Length('grid1');
    for (var i = 1; i <= 32; i++) {
        var no = (i < 10 ? '0' : '') + i;
        var hasValue = false;
        for (var r = 0; r < len; r++) {
            if ((ItsGrid.GetValue('grid1', r, 'CP' + no) || '') != '') {
                hasValue = true;
                break;
            }
        }
        grid.columns[ItsGrid.$colIndex('grid1', 'CP' + no)].visible = hasValue || len == 0;
        grid.columns[ItsGrid.$colIndex('grid1', 'CP' + no + '_N')].visible = hasValue || len == 0;
    }
    grid.refresh();

    ItsMsg.Toast(ItsMsg.CommonMsg.SearchComplete(maria.store.Length()));
};
