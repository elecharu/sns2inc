/* TQM2001_S02: 품질관리 ▶ 부적합관리 ▷ 부적합 폐기출고 조회 */
/* 부적합 판정(TQM2001_R01 사내불량 폐기, TQM2001_S01 외주불량 확정)이 자동으로 만든 기타출고(불량폐기)를 출고일자 기준으로 조회한다.
   기타출고 조회(LOT1002_S01)에는 기타출고 화면에서 등록한 출고만 나오므로 부적합 판정이 만든 출고는 여기서 본다. (2026-12-09) */

/// <reference path="../../Script/reference.js" />

/* 페이지 로드 시 수행 */
ItsPage.Load = function () {

    ItsGrid.Create('grid1', { isCheckBoxGrid: false }, [
        column.create('출고일자', 'OUTDATE', { width: 90, align: 'center' }),
        column.create('출고구분', 'ETCTP', { width: 100, align: 'center', columnType: enumColumnTypes.combo, gpcd: 'ETCTP' }),
        column.create('판정일자', 'JUDGEDATE', { width: 90, align: 'center' }),
        column.create('판정유형', 'JUDGETP', { width: 75, align: 'center', columnType: enumColumnTypes.combo, gpcd: 'JUDGETP' }),
        column.create('불량구분', 'JUDGEBADTP', { width: 75, align: 'center', columnType: enumColumnTypes.combo, gpcd: 'JUDGEBADTP' }),
        column.create('불량명', 'BADNM', { width: 120 }),
        column.create('외주처코드', 'OSCCUSTCD', { width: 90, align: 'center' }),
        column.create('외주처명', 'OSCCUSTNM', { width: 130 }),
        column.create('로트번호', 'LOTKEY', { width: 130, align: 'center' }),
        column.create('품목유형', 'ITEMCG', { width: 80, align: 'center', columnType: enumColumnTypes.combo, gpcd: 'DM100' }),
        column.create('품목코드', 'ITEMCD', { width: 100, align: 'center' }),
        column.create('품명', 'ITEMNM', { width: 160 }),
        column.create('규격', 'ITEMSPEC', { width: 90 }),
        column.create('출고창고', 'WARENM', { width: 100, align: 'center' }),
        column.create('출고수량', 'OUTQTY', { width: 80, columnType: enumColumnTypes.number, decimalPrecision: 0 }),
        column.create('처리자', 'EMPNM', { width: 70, align: 'center' }),
        column.create('사유', 'REMARK', { width: 200 }),
        column.create('등록일시', 'RTIME', { width: 130, align: 'center' }),
        column.create('출고키', 'OUTKEY', { width: 100, align: 'center' }),
        column.create('판정키', 'JUDGEKEY', { width: 80, hidden: true }),
        column.split()
    ]);

    ItsDateRange.SetInitValueFrom('dr_OUTDATE', ItsHelper.GetYearMonth() + '-01');
    ItsCombo.SetValue('cmb_FACTORYCD', '07');   // 공장 기본값 (onChanged 로 품목 find 법인·공장도 들어감)
};

/* 공장이 정해지면 품목 find 에 법인(REF01)·공장(REF03) 넣기. 법인코드는 공장 콤보 목록 줄의 REF01(DC_COMBO FACTORYCD) */
ItsCombo.Event('cmb_FACTORYCD').onChanged = function (value) {
    var companycd = $('#cmb_FACTORYCD').siblings('ul').children('li').filter('[data-value="' + value + '"]').attr('data-ref01');
    if (companycd == undefined || companycd == 'undefined') companycd = '';
    ItsFind.SetRef01('find_ITEMID', companycd);
    ItsFind.SetRef03('find_ITEMID', value);
};

/* 조회 */
ItsButton.EventSearch = function () {
    var maria = new ItsMaria('TQM2001_S02', 'LIST');
    maria.AddPanel('sdiv1');
    maria.CallProc();
    if (maria.isError) {
        maria.ShowErrMsg();
        return;
    }
    ItsGrid.SetStore('grid1', maria.store);
    ItsGrid.Get('grid1').autoSizeColumns();
    ItsMsg.Toast(ItsMsg.CommonMsg.SearchComplete(maria.store.Length()));
};
