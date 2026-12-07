/* TQM2001_S01: 품질관리 ▶ 부적합관리 ▷ 부적합 판정조회 */
/* 판정일자 기준으로 부적합 판정이력과 후처리 여부를 조회한다.
   후처리 후 재고가 불량창고에서 다른 창고로 옮겨지면 판정등록(TQM2001_R01)에서는 안 보이므로 여기서 본다.
   2026-12-02 외주불량은 판정 때 외주불량창고로 옮겨지고, 여기서 [확정] 하면 폐기창고 이동 + 자동 기타출고(불량폐기). [확정취소] 는 ERP 마감 전만. */

/// <reference path="../../Script/reference.js" />

/* 페이지 로드 시 수행 */
ItsPage.Load = function () {

    ItsGrid.Create('grid1', { isCheckBoxGrid: true }, [
        column.create('상태', 'STATUSNM', { width: 85, align: 'center' }),
        column.create('판정일자', 'JUDGEDATE', { width: 90, align: 'center' }),
        column.create('판정유형', 'JUDGETP', { width: 75, align: 'center', columnType: enumColumnTypes.combo, gpcd: 'JUDGETP' }),
        column.create('불량구분', 'JUDGEBADTP', { width: 75, align: 'center', columnType: enumColumnTypes.combo, gpcd: 'JUDGEBADTP' }),
        column.create('불량명', 'BADNM', { width: 120 }),
        column.create('로트번호', 'LOTKEY', { width: 130, align: 'center' }),
        column.create('품목유형', 'ITEMCG', { width: 80, align: 'center', columnType: enumColumnTypes.combo, gpcd: 'DM100' }),
        column.create('품목코드', 'ITEMCD', { width: 90, align: 'center' }),
        column.create('품명', 'ITEMNM', { width: 150 }),
        column.create('규격', 'ITEMSPEC', { width: 90 }),
        column.create('출고창고', 'WARENM', { width: 100, align: 'center' }),   // 2026-12-07 판정창고 → 출고창고 (판정 때 꺼낸 창고)
        column.create('입고창고', 'INWARENM', { width: 100, align: 'center' }),   // 2026-12-07 판정 때 이동한 창고
        column.create('현재창고', 'NOWWARENM', { width: 100, align: 'center' }),
        column.create('외주처코드', 'OSCCUSTCD', { width: 90, align: 'center' }),   // 2026-12-07
        column.create('거래처명', 'OSCCUSTNM', { width: 130 }),   // 2026-12-07 외주처명
        column.create('판정수량', 'JUDGEQTY', { width: 70, columnType: enumColumnTypes.number, decimalPrecision: 0 }),
        column.create('판정자', 'EMPNM', { width: 70, align: 'center' }),
        column.create('비고', 'REMARK', { width: 150 }),
        column.create('후처리', 'PROCYN', { width: 55, columnType: enumColumnTypes.check }),
        column.create('후처리일시', 'PROCTIME', { width: 120, align: 'center' }),
        column.create('후처리화면', 'PROCPRGNM', { width: 130 }),
        column.create('확정일자', 'CONFIRMDATE', { width: 90, align: 'center' }),
        column.create('확정자', 'EMPNM_CONFIRM', { width: 70, align: 'center' }),
        column.create('판정키', 'JUDGEKEY', { width: 80, hidden: true }),
        column.split()
    ]);

    ItsDateRange.SetInitValueFrom('dr_JUDGEDATE', ItsHelper.GetYearMonth() + '-01');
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
    var maria = new ItsMaria('TQM2001_S01', 'LIST');
    maria.AddPanel('sdiv1');
    maria.CallProc();
    if (maria.isError) {
        maria.ShowErrMsg();
        return;
    }
    ItsGrid.SetStore('grid1', maria.store.YnToBool('PROCYN'));
    ItsGrid.Get('grid1').autoSizeColumns();
    ItsMsg.Toast(ItsMsg.CommonMsg.SearchComplete(maria.store.Length()));
};

/* [확정] → 체크한 외주불량 판정 검사 후 확정일자·확정자 팝업 (외주불량창고 → 폐기창고 + 자동 기타출고) */
ItsButton.Event('btn_CONFIRM').onClick = function () {
    var cnt = 0;
    for (var i = 0; i < ItsGrid.Length('grid1'); i++) {
        if (!ItsGrid.IsChecked('grid1', i)) continue;

        var row = ItsGrid.GetRowData('grid1', i);
        if (row.OSCYN != 'Y') {
            ItsMsg.Alert('[' + row.JUDGEDATE + ' ' + row.LOTKEY + '] 외주불량으로 판정·이동된 건만 확정할 수 있습니다.');
            return;
        }
        if (row.CONFIRMYN == 'Y') {
            ItsMsg.Alert('[' + row.JUDGEDATE + ' ' + row.LOTKEY + '] 이미 확정된 판정입니다.');
            return;
        }
        cnt++;
    }
    if (cnt == 0) {
        ItsMsg.Alert('확정할 외주불량 판정을 체크하십시오.');
        return;
    }

    ItsDate.SetValue('pop1_date_CONFIRMDATE', ItsHelper.GetYearMonthDay());
    ItsFind.SetValue('pop1_find_EMPCD_CONFIRM', ItsPage.EMPCD);
    $('#pop1').height(170);   // Type="add" 팝업은 열 때마다 45px 씩 커지는 라이브러리 버그가 있어 되돌림
    ItsPop.Open('pop1');
};

/* 팝업 [확정] → 체크한 판정 확정 */
ItsPop.Event('pop1').onAddBtnClick = function () {
    var maria = new ItsMaria('TQM2001_S01', 'CONFIRM');
    maria.AddPanel('pdiv1');
    for (var i = 0; i < ItsGrid.Length('grid1'); i++) {
        if (ItsGrid.IsChecked('grid1', i)) {
            maria.AddList('JUDGEKEY_LIST', ItsGrid.GetValue('grid1', i, 'JUDGEKEY'));
        }
    }
    maria.CallProc();
    if (maria.isError) {
        maria.ShowErrMsg();
        return;
    }
    ItsMsg.Toast('확정 되었습니다.');
    ItsPop.Close('pop1');
    ItsButton.EventSearch();
};

ItsPop.Event('pop1').onCancelBtnClick = function () {
    ItsPop.Close('pop1');
};

/* [판정삭제] → 체크한 판정 삭제 (2026-12-07). 후처리 전 판정만: 판정 때 옮긴 재고를 불량창고로 되돌리고 판정이력을 지워 미판정수량을 복원한다
   확정된 판정·클레임 등록된 귀책처·월·ERP 마감 일자는 프로시저가 막는다. 불량조회·로트추적은 판정이력을 바로 읽으므로 따로 처리하지 않는다 */
ItsButton.Event('btn_JUDGEDEL').onClick = function () {
    var cnt = 0;
    for (var i = 0; i < ItsGrid.Length('grid1'); i++) {
        if (!ItsGrid.IsChecked('grid1', i)) continue;

        var row = ItsGrid.GetRowData('grid1', i);
        if (row.CONFIRMYN == 'Y') {
            ItsMsg.Alert('[' + row.JUDGEDATE + ' ' + row.LOTKEY + '] 확정된 판정입니다. 확정취소를 먼저 하세요.');
            return;
        }
        cnt++;
    }
    if (cnt == 0) {
        ItsMsg.Alert('삭제할 판정을 체크하십시오.');
        return;
    }

    ItsMsg.Confirm(cnt + '건 판정을 삭제하시겠습니까?\n(옮긴 재고는 불량창고로 되돌아가고 미판정수량이 복원됩니다.)', function () {
        var maria = new ItsMaria('TQM2001_S01', 'CANCEL_JUDGE');
        for (var i = 0; i < ItsGrid.Length('grid1'); i++) {
            if (ItsGrid.IsChecked('grid1', i)) {
                maria.AddList('JUDGEKEY_LIST', ItsGrid.GetValue('grid1', i, 'JUDGEKEY'));
            }
        }
        maria.CallProc();
        if (maria.isError) {
            maria.ShowErrMsg();
            return;
        }
        ItsMsg.Toast('판정이 삭제 되었습니다.');
        ItsButton.EventSearch();
    });
};

/* [확정취소] → 체크한 확정 판정을 되돌림 (기타출고 ERP D 송신, 폐기창고 이동 취소. ERP 마감 일자면 불가) */
ItsButton.Event('btn_CANCEL').onClick = function () {
    var cnt = 0;
    for (var i = 0; i < ItsGrid.Length('grid1'); i++) {
        if (!ItsGrid.IsChecked('grid1', i)) continue;

        var row = ItsGrid.GetRowData('grid1', i);
        if (row.CONFIRMYN != 'Y') {
            ItsMsg.Alert('[' + row.JUDGEDATE + ' ' + row.LOTKEY + '] 확정되지 않은 판정입니다.');
            return;
        }
        cnt++;
    }
    if (cnt == 0) {
        ItsMsg.Alert('확정취소할 판정을 체크하십시오.');
        return;
    }

    ItsMsg.Confirm(cnt + '건 확정을 취소하시겠습니까?', function () {
        var maria = new ItsMaria('TQM2001_S01', 'CANCEL_CONFIRM');
        for (var i = 0; i < ItsGrid.Length('grid1'); i++) {
            if (ItsGrid.IsChecked('grid1', i)) {
                maria.AddList('JUDGEKEY_LIST', ItsGrid.GetValue('grid1', i, 'JUDGEKEY'));
            }
        }
        maria.CallProc();
        if (maria.isError) {
            maria.ShowErrMsg();
            return;
        }
        ItsMsg.Toast('확정취소 되었습니다.');
        ItsButton.EventSearch();
    });
};