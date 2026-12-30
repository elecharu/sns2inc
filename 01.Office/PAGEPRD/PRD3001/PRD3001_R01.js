/// <reference path="../../Script/reference.js" />

/* 페이지 로드 */
ItsPage.Load = function () {
    // 왼쪽: 작업지시
    ItsGrid.Create('grid_INS', { isCheckBoxGrid: false }, [
        column.create('지시일자', 'INSDATE', { width: 90, align: 'center' }),
        column.create('품목코드', 'ITEMCD', { width: 110 }),
        column.create('품명', 'ITEMNM', { width: 170 }),
        column.create('공정', 'PRCNM', { width: 90, align: 'center' }),
        column.create('라인', 'EQMNM', { width: 100, align: 'center' }),
        column.create('주야', 'DNTPNM', { width: 55, align: 'center' }),
        column.create('상태', 'WORKSTTNM', { width: 80, align: 'center' }),
        column.create('양품', 'GOODQTY', { width: 70, columnType: enumColumnTypes.number, decimalPrecision: 0 }),
        column.create('불량', 'BADQTY', { width: 70, columnType: enumColumnTypes.number, decimalPrecision: 0 }),
        column.create('작업지시번호', 'PRDINSKEY', { width: 150, align: 'center' }),
        column.split()
    ]);

    // 오른쪽 위: 공정 현황 (작업이력 = 작업조)
    ItsGrid.Create('grid_WORK', { isCheckBoxGrid: false }, [
        column.create('작업일', 'WORKDATE', { width: 90, align: 'center' }),
        column.create('주야', 'DNTPNM', { width: 55, align: 'center' }),
        column.create('공정', 'PRCNM', { width: 100, align: 'center' }),
        column.create('라인', 'EQMNM', { width: 120, align: 'center' }),
        column.create('상태', 'WORKSTTNM', { width: 80, align: 'center' }),
        column.create('작업시작', 'WORKSTIME', { width: 130, align: 'center' }),
        column.create('작업종료', 'WORKETIME', { width: 130, align: 'center' }),
        column.create('실적건수', 'RSTCNT', { width: 80, columnType: enumColumnTypes.number, decimalPrecision: 0 }),
        column.create('양품수량', 'GOODQTY', { width: 90, columnType: enumColumnTypes.number, decimalPrecision: 0 }),
        column.create('불량수량', 'BADQTY', { width: 90, columnType: enumColumnTypes.number, decimalPrecision: 0 }),
        column.split()
    ]);

    // 아래 왼쪽: 공정완성 실적 (삭제 대상). 삭제불가 사유(DELMSG)가 있으면 삭제 못 하는 줄
    ItsGrid.Create('grid_RST', { isCheckBoxGrid: true }, [
        column.create('작업일', 'WORKDATE', { width: 90, align: 'center' }),
        column.create('실적시각', 'RSTTIME', { width: 130, align: 'center' }),
        column.create('라인', 'EQMNM', { width: 100, align: 'center' }),
        column.create('공정', 'PRCNM', { width: 90, align: 'center' }),
        column.create('실적로트번호', 'LOTKEY', { width: 150, align: 'center' }),
        column.create('양품수량', 'GOODQTY', { width: 80, columnType: enumColumnTypes.number, decimalPrecision: 0 }),
        column.create('불량수량', 'BADQTY', { width: 80, columnType: enumColumnTypes.number, decimalPrecision: 0 }),
        column.create('생산수량', 'PRODQTY', { width: 80, columnType: enumColumnTypes.number, decimalPrecision: 0 }),
        column.create('현재고', 'STOCKQTY', { width: 80, columnType: enumColumnTypes.number, decimalPrecision: 0 }),
        column.create('삭제불가 사유', 'DELMSG', { width: 150, align: 'center' }),
        column.split()
    ]);

    // 아래 오른쪽 탭
    ItsGrid.Create('grid_BAD', { isCheckBoxGrid: false }, [
        column.create('불량명', 'BADNM', { width: 140 }),
        column.create('불량상세', 'BADDETAIL', { width: 100 }),
        column.create('불량수량', 'BADQTY', { width: 80, columnType: enumColumnTypes.number, decimalPrecision: 0 }),
        column.create('비고', 'REMARK', { width: 160 }),
        column.split()
    ]);
    ItsGrid.Create('grid_NON', { isCheckBoxGrid: false }, [
        column.create('비가동', 'NONNM', { width: 130 }),
        column.create('시작', 'NONSTIME', { width: 130, align: 'center' }),
        column.create('종료', 'NONETIME', { width: 130, align: 'center' }),
        column.create('비가동(분)', 'NONMIN', { width: 80, columnType: enumColumnTypes.number, decimalPrecision: 0 }),
        column.create('문제점', 'PROBLEM', { width: 150 }),
        column.create('조치사항', 'SOLUTION', { width: 150 }),
        column.split()
    ]);
    ItsGrid.Create('grid_EMP', { isCheckBoxGrid: false }, [
        column.create('사원코드', 'EMPCD', { width: 110, align: 'center' }),
        column.create('작업자', 'EMPNM', { width: 130 }),
        column.create('비고', 'REMARK', { width: 200 }),
        column.split()
    ]);
    ItsGrid.Create('grid_USE', { isCheckBoxGrid: false }, [
        column.create('투입로트', 'USELOTKEY', { width: 150, align: 'center' }),
        column.create('품목코드', 'ITEMCD', { width: 110 }),
        column.create('품명', 'ITEMNM', { width: 160 }),
        column.create('창고', 'WARENM', { width: 100, align: 'center' }),
        column.create('사용수량', 'USEQTY', { width: 90, columnType: enumColumnTypes.number, decimalPrecision: 0 }),
        column.split()
    ]);

    ItsDateRange.SetInitValueFrom('dateR_INSDATE', ItsHelper.GetYearMonth() + '-01');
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

/* 조회: 작업지시 목록. 지시를 고르면 공정 현황 → 실적 → 상세 순서로 이어서 조회 */
ItsButton.EventSearch = function () {
    var maria = new ItsMaria('PRD3001_R01', 'LIST_INS');
    maria.AddPanel('sdiv1');
    maria.CallProc();
    if (maria.isError) {
        maria.ShowErrMsg();
        return;
    }

    ItsGrid.Clear('grid_WORK');
    ItsGrid.Clear('grid_RST');
    ItsGrid.Clear('grid_BAD');
    ItsGrid.Clear('grid_NON');
    ItsGrid.Clear('grid_EMP');
    ItsGrid.Clear('grid_USE');
    ItsGrid.SetStore('grid_INS', maria.store);   // 조회 결과가 있으면 첫 행 선택(onSelect)으로 하위 조회가 이어짐
    ItsMsg.Toast(ItsMsg.CommonMsg.SearchComplete(maria.store.Length()));
};

/* 작업지시 선택: 공정 현황 조회 */
ItsGrid.Event('grid_INS').onSelect = function (rowIndex, field) {
    var maria = new ItsMaria('PRD3001_R01', 'LIST_WORK');
    maria.AddParam('PRDINSKEY', ItsGrid.GetValue('grid_INS', rowIndex, 'PRDINSKEY'));
    maria.CallProc();
    if (maria.isError) {
        maria.ShowErrMsg();
        return;
    }

    ItsGrid.Clear('grid_RST');
    ItsGrid.Clear('grid_BAD');
    ItsGrid.Clear('grid_NON');
    ItsGrid.Clear('grid_EMP');
    ItsGrid.Clear('grid_USE');
    ItsGrid.SetStore('grid_WORK', maria.store);   // 첫 행 선택(onSelect)으로 실적 조회가 이어짐
};

/* 공정 현황(작업조) 선택: 그 작업조의 공정완성 실적 조회 */
ItsGrid.Event('grid_WORK').onSelect = function (rowIndex, field) {
    var maria = new ItsMaria('PRD3001_R01', 'LIST_RST');
    maria.AddParam('PRDINSKEY', ItsGrid.GetValue('grid_INS', ItsGrid.GetCurrentIndex('grid_INS'), 'PRDINSKEY'));
    maria.AddParam('PRDWORKKEY', ItsGrid.GetValue('grid_WORK', rowIndex, 'PRDWORKKEY'));
    maria.CallProc();
    if (maria.isError) {
        maria.ShowErrMsg();
        return;
    }

    ItsGrid.Clear('grid_BAD');
    ItsGrid.Clear('grid_NON');
    ItsGrid.Clear('grid_EMP');
    ItsGrid.Clear('grid_USE');
    ItsGrid.SetStore('grid_RST', maria.store);   // 첫 행 선택(onSelect)으로 상세 조회가 이어짐
};

/* 실적 선택: 불량·비가동·작업자·소요자재 */
ItsGrid.Event('grid_RST').onSelect = function (rowIndex, field) {
    var maria = new ItsMaria('PRD3001_R01', 'LIST_DETAIL');
    maria.AddParam('PRDRSTKEY', ItsGrid.GetValue('grid_RST', rowIndex, 'PRDRSTKEY'));
    maria.AddParam('PRDWORKKEY', ItsGrid.GetValue('grid_RST', rowIndex, 'PRDWORKKEY'));
    maria.CallProc();
    if (maria.isError) {
        maria.ShowErrMsg();
        return;
    }

    ItsGrid.SetStore('grid_BAD', maria.store);
    ItsGrid.SetStore('grid_NON', maria.storeExtend1);
    ItsGrid.SetStore('grid_EMP', maria.storeExtend2);
    ItsGrid.SetStore('grid_USE', maria.storeExtend3);
};

/* 탭을 바꾸면 그 탭 그리드의 칸 폭을 맞춘다 */
ItsTab.Event('tab1').onTabChanged = function (newPanel) {
    var grids = ['grid_BAD', 'grid_NON', 'grid_EMP', 'grid_USE'];
    ItsGrid.Get(grids[newPanel]).autoSizeColumns();
};

/* 삭제: 공정완성 실적에서 체크한 실적로트 삭제 (삭제 권한자만, 사유 필수 → 사유 팝업). 삭제 못 하는 사유가 있는 줄은 막고, 재고·ERP 는 프로시저가 처리 */
ItsButton.EventDelete = function () {
    // 삭제 권한(사용자ID관리 실적삭제권한)을 먼저 한 번만 확인
    var chk = new ItsMaria('PRD3001_R01', 'CHK_AUTH');
    chk.CallProc();
    if (chk.isError) {
        chk.ShowErrMsg();
        return;
    }

    var cnt = 0;
    for (var i = 0; i < ItsGrid.Length('grid_RST'); i++) {
        if (!ItsGrid.IsChecked('grid_RST', i)) continue;

        var delmsg = ItsHelper.ToString(ItsGrid.GetValue('grid_RST', i, 'DELMSG')).trim();
        if (delmsg != '') {
            ItsMsg.Alert('삭제할 수 없는 실적이 선택되어 있습니다.\n- 실적로트: ' + ItsGrid.GetValue('grid_RST', i, 'LOTKEY') + '\n- 사유: ' + delmsg);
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
        for (var i = 0; i < ItsGrid.Length('grid_RST'); i++) {
            if (!ItsGrid.IsChecked('grid_RST', i)) continue;

            var maria = new ItsMaria('PRD3001_R01', 'DEL');
            maria.AddParam('LOTKEY', ItsGrid.GetValue('grid_RST', i, 'LOTKEY'));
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
