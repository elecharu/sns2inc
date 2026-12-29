/// <reference path="../../Script/reference.js" />

// 2026-12-29 자주검사 품질현황: 위 = 라인별 현황(검사 건수·합격률·판정 항목 수), 아래 = 불합격 검사항목 순위. 불합격이 있는 라인은 프로시저가 분홍 줄로 내려줌

/* 페이지 로드 */
ItsPage.Load = function () {
    ItsGrid.Create('grid_LINE', { isCheckBoxGrid: false, isSubTotalGrid: false }, [
        column.create('작업장', 'LINENM', { width: 100, align: 'center' }),
        column.create('라인', 'EQMNM', { width: 140 }),
        column.create('검사 건수', 'TQMCNT', { width: 80, align: 'right' }),
        column.create('합격', 'OKCNT', { width: 60, align: 'right' }),
        column.create('불합격', 'NGCNT', { width: 60, align: 'right' }),
        column.create('합격률(%)', 'OKRATE', { width: 80, align: 'right' }),
        column.create('판정 항목 수', 'KNDCNT', { width: 90, align: 'right' }),
        column.create('불합격 항목 수', 'KNDNGCNT', { width: 100, align: 'right' }),
        column.create('항목 합격률(%)', 'KNDOKRATE', { width: 100, align: 'right' }),
        column.split()
    ]);

    ItsGrid.Create('grid_NG', { isCheckBoxGrid: false, isSubTotalGrid: false }, [
        column.create('검사항목', 'STDNM', { width: 140 }),
        column.create('세부항목', 'STDPART', { width: 100, align: 'center' }),
        column.create('세부공정', 'PRCDETAILNM', { width: 90, align: 'center' }),
        column.create('판정 수', 'KNDCNT', { width: 70, align: 'right' }),
        column.create('불합격', 'KNDNGCNT', { width: 70, align: 'right' }),
        column.create('불합격률(%)', 'NGRATE', { width: 90, align: 'right' }),
        column.create('발생 라인 수', 'LINECNT', { width: 90, align: 'right' }),
        column.split()
    ]);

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
    ItsGrid.Clear('grid_LINE');
    ItsGrid.Clear('grid_NG');

    var maria = new ItsMaria('PRD5001_S04', 'LIST');
    maria.AddPanel('sdiv1');
    maria.CallProc();
    if (maria.isError) {
        maria.ShowErrMsg();
        return;
    }

    ItsGrid.SetStore('grid_LINE', maria.store);
    ItsGrid.SetStore('grid_NG', maria.storeExtend1);
    ItsMsg.Toast(ItsMsg.CommonMsg.SearchComplete(maria.store.Length()));
};