/// <reference path="../../Script/reference.js" />

/* 페이지 로드 */
ItsPage.Load = function () {
    // 생산실적로트 (실적로트 1건 = 1줄). 삭제 가능 여부(DELMSG)가 비어 있지 않으면 삭제 못 하는 사유
    ItsGrid.Create('grid1', { isCheckBoxGrid: true }, [
        column.create('생산일자', 'WORKDATE', { width: 90, align: 'center' }),
        column.create('주야구분', 'DNTPNM', { width: 70, align: 'center' }),
        column.create('실적시각', 'RSTTIME', { width: 130, align: 'center' }),
        column.create('라인', 'EQMNM', { width: 120, align: 'center' }),
        column.create('공정', 'PRCNM', { width: 100, align: 'center' }),
        column.create('품목코드', 'ITEMCD', { width: 120 }),
        column.create('품명', 'ITEMNM', { width: 200 }),
        column.create('규격', 'ITEMSPEC', { width: 120 }),
        column.create('실적로트번호', 'LOTKEY', { width: 150, align: 'center' }),
        column.create('양품수량', 'GOODQTY', { width: 80, columnType: enumColumnTypes.number, decimalPrecision: 0 }),
        column.create('불량수량', 'BADQTY', { width: 80, columnType: enumColumnTypes.number, decimalPrecision: 0 }),
        column.create('생산수량', 'PRODQTY', { width: 80, columnType: enumColumnTypes.number, decimalPrecision: 0 }),
        column.create('현재고', 'STOCKQTY', { width: 80, columnType: enumColumnTypes.number, decimalPrecision: 0 }),
        column.create('작업자', 'WORKEMPNM', { width: 120 }),
        column.create('삭제불가 사유', 'DELMSG', { width: 160, align: 'center' }),
        column.split()
    ]);

    ItsDateRange.SetInitValueFrom('dateR_WORKDATE', ItsHelper.GetYearMonth() + '-01');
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
    var maria = new ItsMaria('PRD3001_R01', 'LIST');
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

/* 삭제: 체크한 실적로트 삭제 (삭제 권한자만, 사유 필수 → 사유 팝업). 삭제 못 하는 사유가 있는 줄은 막고, 재고·ERP 는 프로시저가 처리 */
ItsButton.EventDelete = function () {
    var cnt = 0;
    for (var i = 0; i < ItsGrid.Length('grid1'); i++) {
        if (!ItsGrid.IsChecked('grid1', i)) continue;

        var delmsg = ItsHelper.ToString(ItsGrid.GetValue('grid1', i, 'DELMSG')).trim();
        if (delmsg != '') {
            ItsMsg.Alert('삭제할 수 없는 실적이 선택되어 있습니다.\n- 실적로트: ' + ItsGrid.GetValue('grid1', i, 'LOTKEY') + '\n- 사유: ' + delmsg);
            return;
        }
        cnt++;
    }

    if (cnt == 0) {
        ItsMsg.Alert('삭제할 실적을 선택하세요.');
        return;
    }

    ItsPage.InitData('pdiv1');
    $('#pop1').height(170);   // Type="add" 팝업은 열 때마다 45px 씩 커지는 라이브러리 버그가 있어 되돌림
    ItsPop.Open('pop1');
};

ItsPop.Event('pop1').onAddBtnClick = function () {
    var REASON = ItsHelper.ToString(ItsText.GetValue('pop1_txt_DELREASON')).trim();
    if (REASON == '') {
        ItsMsg.Alert('삭제 사유를 입력하세요.');
        return;
    }

    ItsMsg.Confirm('선택한 생산실적을 삭제하시겠습니까?\n(투입로트 재고가 되돌아가고, 실적로트 재고는 지워지며, ERP에 삭제가 송신됩니다.)', function () {
        var cnt = 0;
        for (var i = 0; i < ItsGrid.Length('grid1'); i++) {
            if (!ItsGrid.IsChecked('grid1', i)) continue;

            var maria = new ItsMaria('PRD3001_R01', 'DEL');
            maria.AddParam('LOTKEY', ItsGrid.GetValue('grid1', i, 'LOTKEY'));
            maria.AddParam('DELREASON', REASON);
            maria.CallProc();
            if (maria.isError) {
                maria.ShowErrMsg();
                ItsButton.EventSearch();   // 앞에서 지운 건 반영
                return;
            }
            cnt++;
        }

        ItsPop.Close('pop1');
        ItsMsg.Toast(ItsMsg.CommonMsg.DeleteComplete(cnt));
        ItsButton.EventSearch();
    });
};

ItsPop.Event('pop1').onCancelBtnClick = function () {
    ItsPop.Close('pop1');
};
