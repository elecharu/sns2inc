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

    // 실적 수정 팝업: 불량(코드별 수량) / 비가동 (수기 추가·수정·삭제)
    // 콤보는 DC_COMBO 의 BADCD/NONCD 가지가 이 DB 에 없는 컬럼(BADTP/NONTP)을 봐서 오류가 나므로 쿼리를 직접 준다 (오류 나면 그리드 생성이 중단돼 팝업이 안 열림)
    ItsGrid.Create('pop2_grid_BAD', { isCheckBoxGrid: true }, [
        column.create('불량명', 'BADCD', { width: 160, columnType: enumColumnTypes.combo, gpcd: "SELECT BADNM AS Label, BADCD AS Value FROM MSTBAD WHERE USEYN = 'Y' ORDER BY BADCD", readOnly: false }),
        column.create('불량수량', 'BADQTY', { width: 90, columnType: enumColumnTypes.number, decimalPrecision: 0, readOnly: false }),
        column.split()
    ]);
    ItsGrid.Create('pop2_grid_NON', { isCheckBoxGrid: true }, [
        column.create('비가동', 'NONCD', { width: 130, columnType: enumColumnTypes.combo, gpcd: "SELECT MIN(NONNM) AS Label, NONCD AS Value FROM MSTNON WHERE USEYN = 'Y' GROUP BY NONCD ORDER BY NONCD", readOnly: false }),
        column.create('시작일시', 'NONSTIME', { width: 140, align: 'center', readOnly: false }),
        column.create('종료일시', 'NONETIME', { width: 140, align: 'center', readOnly: false }),
        column.create('분', 'NONMIN', { width: 55, columnType: enumColumnTypes.number, decimalPrecision: 0 }),
        column.create('비가동키', 'PRDNONKEY', { width: 90, align: 'center', hidden: true }),
        column.split()
    ]);

    // 팝업 안 그리드 콤보 목록이 화면 왼쪽 위에 뜨는 문제 보정 (MST3001_R05 와 같은 방식)
    //  ItsGrid.css 의 .wj-listbox { position:fixed; transform:initial !important } 때문에 팝업 기준 좌표가 지워지므로, 목록을 띄운 뒤 셀 바로 아래(공간이 없으면 위)로 다시 놓는다.
    var orgShowPopup = wijmo.showPopup;
    wijmo.showPopup = function (popup, ref) {
        var ret = orgShowPopup.apply(this, arguments);
        if (ref instanceof HTMLElement && popup.parentElement != document.body && $(ref).closest('.ui-dialog').length > 0) {
            var rc = ref.getBoundingClientRect();
            var top = rc.bottom;
            if (top + popup.offsetHeight > window.innerHeight && rc.top > popup.offsetHeight) top = rc.top - popup.offsetHeight;
            popup.style.left = Math.max(0, Math.min(rc.left, window.innerWidth - popup.offsetWidth)) + 'px';
            popup.style.top = top + 'px';
        }
        return ret;
    };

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

/* 저장(수정): 공정완성 실적에서 체크한 실적 1건의 작업일·설비·양품·불량·비가동을 팝업에서 고친다 (수정 권한 = 삭제와 같은 실적삭제권한, 프로시저가 확인) */
var editRstKey = '';   // 수정 중인 생산실적
var baseSumQty = 0;    // 수정 전 생산수량 (양품 + 불량)

ItsButton.EventSave = function () {
    var row = -1;
    var cnt = 0;
    for (var i = 0; i < ItsGrid.Length('grid_RST'); i++) {
        if (!ItsGrid.IsChecked('grid_RST', i)) continue;
        row = i;
        cnt++;
    }

    if (cnt == 0) {
        ItsMsg.Alert('수정할 실적을 선택하세요.');
        return;
    }
    if (cnt > 1) {
        ItsMsg.Alert('수정은 한 번에 한 건만 할 수 있습니다.');
        return;
    }

    var maria = new ItsMaria('PRD3001_R01', 'LOAD_EDIT');
    maria.AddParam('PRDRSTKEY', ItsGrid.GetValue('grid_RST', row, 'PRDRSTKEY'));
    maria.CallProc();
    if (maria.isError) {
        maria.ShowErrMsg();
        return;
    }

    editRstKey = ItsGrid.GetValue('grid_RST', row, 'PRDRSTKEY');
    var head = maria.store.FirstRecord();
    baseSumQty = Number(head.SUMQTY) || 0;

    $('#pop2').height(580);   // Type="add" 팝업은 열 때마다 45px 씩 커지는 라이브러리 버그가 있어 되돌림
    ItsPop.Open('pop2');

    ItsDate.SetValue('pop2_date_WORKDATE', head.WORKDATE);
    ItsCombo.SetRef01('pop2_cmb_NEWEQMCD', head.LINECD);
    ItsCombo.SetRef02('pop2_cmb_NEWEQMCD', head.PRCCD);
    ItsCombo.SetValue('pop2_cmb_NEWEQMCD', head.EQMCD);
    ItsNum.SetValue('pop2_num_GOODQTY', head.GOODQTY);
    ItsGrid.SetStore('pop2_grid_BAD', maria.storeExtend1);
    ItsGrid.SetStore('pop2_grid_NON', maria.storeExtend2);
    ShowEditSum();
};

/* 불량 신규 / 삭제 (저장 때 한 번에 반영) */
ItsButton.Event('pop2_btn_BAD_ADD').onClick = function () {
    ItsGrid.AddRow('pop2_grid_BAD', ItsGrid.Length('pop2_grid_BAD'), { isRowCheck: false, BADCD: '', BADQTY: 0 });
};

ItsButton.Event('pop2_btn_BAD_DEL').onClick = function () {
    if (!ItsGrid.HasChecked('pop2_grid_BAD')) {
        ItsMsg.Alert('삭제할 불량 줄을 체크하세요.');
        return;
    }
    for (var i = ItsGrid.Length('pop2_grid_BAD') - 1; i >= 0; i--) {
        if (ItsGrid.IsChecked('pop2_grid_BAD', i)) {
            ItsGrid.RemoveRow('pop2_grid_BAD', i);
        }
    }
    ChangeGoodByBad();
};

/* 비가동 신규 / 삭제 (이 작업에 비가동 내역이 없어도 수기로 추가할 수 있다) */
ItsButton.Event('pop2_btn_NON_ADD').onClick = function () {
    ItsGrid.AddRow('pop2_grid_NON', ItsGrid.Length('pop2_grid_NON'), { isRowCheck: false, PRDNONKEY: '', NONCD: '', NONSTIME: '', NONETIME: '', NONMIN: 0 });
};

ItsButton.Event('pop2_btn_NON_DEL').onClick = function () {
    if (!ItsGrid.HasChecked('pop2_grid_NON')) {
        ItsMsg.Alert('삭제할 비가동 줄을 체크하세요.');
        return;
    }
    for (var i = ItsGrid.Length('pop2_grid_NON') - 1; i >= 0; i--) {
        if (ItsGrid.IsChecked('pop2_grid_NON', i)) {
            ItsGrid.RemoveRow('pop2_grid_NON', i);
        }
    }
};

/* 불량을 고치면 양품수량 = 기존 생산수량 - 불량합계 로 자동 전환 (양품 + 불량 = 기존 생산수량 유지) */
ItsGrid.Event('pop2_grid_BAD').onChanged = function (row, field) {
    ChangeGoodByBad();
};

ItsNum.Event('pop2_num_GOODQTY').onChanged = function () {
    ShowEditSum();
};

function ChangeGoodByBad() {
    var bad = 0;
    for (var i = 0; i < ItsGrid.Length('pop2_grid_BAD'); i++) {
        bad += Number(ItsGrid.GetValue('pop2_grid_BAD', i, 'BADQTY')) || 0;
    }
    ItsNum.SetValue('pop2_num_GOODQTY', Math.max(baseSumQty - bad, 0));
    ShowEditSum();
}

function ShowEditSum() {
    var bad = 0;
    for (var i = 0; i < ItsGrid.Length('pop2_grid_BAD'); i++) {
        bad += Number(ItsGrid.GetValue('pop2_grid_BAD', i, 'BADQTY')) || 0;
    }
    ItsDisplay.SetValue('pop2_dsp_BADQTY', bad);
    ItsDisplay.SetValue('pop2_dsp_SUMQTY', (Number(ItsNum.GetValue('pop2_num_GOODQTY')) || 0) + bad);
}

/* 저장: 작업일·설비·양품·불량·비가동을 한 번에 (재고·ERP 는 프로시저가 처리) */
ItsPop.Event('pop2').onAddBtnClick = function () {
    ItsGrid.FinishEditing('pop2_grid_BAD');
    ItsGrid.FinishEditing('pop2_grid_NON');

    for (var i = 0; i < ItsGrid.Length('pop2_grid_BAD'); i++) {
        if (ItsHelper.ToString(ItsGrid.GetValue('pop2_grid_BAD', i, 'BADCD')).trim() == '') {
            ItsMsg.Alert('불량명을 선택하세요.');
            return;
        }
    }
    for (var j = 0; j < ItsGrid.Length('pop2_grid_NON'); j++) {
        if (ItsHelper.ToString(ItsGrid.GetValue('pop2_grid_NON', j, 'NONCD')).trim() == '') {
            ItsMsg.Alert('비가동을 선택하세요.');
            return;
        }
    }

    ItsMsg.Confirm('수정한 내용을 저장하고 ERP 에 다시 송신합니다. 저장하시겠습니까?', function () {
        var maria = new ItsMaria('PRD3001_R01', 'SAVE_EDIT');
        maria.AddParam('PRDRSTKEY', editRstKey);
        maria.AddPanel('pdiv2');
        maria.AddParam('BADCDLIST', '');
        maria.AddParam('BADQTYLIST', '');
        maria.AddParam('PRDNONKEYLIST', '');
        maria.AddParam('NONCDLIST', '');
        maria.AddParam('NONSTIMELIST', '');
        maria.AddParam('NONETIMELIST', '');
        for (var b = 0; b < ItsGrid.Length('pop2_grid_BAD'); b++) {
            maria.AddList('BADCDLIST', ItsGrid.GetValue('pop2_grid_BAD', b, 'BADCD'));
            maria.AddList('BADQTYLIST', ItsGrid.GetValue('pop2_grid_BAD', b, 'BADQTY'));
        }
        for (var n = 0; n < ItsGrid.Length('pop2_grid_NON'); n++) {
            maria.AddList('PRDNONKEYLIST', ItsHelper.ToString(ItsGrid.GetValue('pop2_grid_NON', n, 'PRDNONKEY')));
            maria.AddList('NONCDLIST', ItsGrid.GetValue('pop2_grid_NON', n, 'NONCD'));
            maria.AddList('NONSTIMELIST', ItsGrid.GetValue('pop2_grid_NON', n, 'NONSTIME'));
            maria.AddList('NONETIMELIST', ItsGrid.GetValue('pop2_grid_NON', n, 'NONETIME'));
        }
        maria.CallProc();
        if (maria.isError) {
            maria.ShowErrMsg();
            return;
        }

        ItsPop.Close('pop2');
        ItsMsg.Toast(ItsMsg.CommonMsg.SaveComplete(1));
        ItsButton.EventSearch();
    });
};

ItsPop.Event('pop2').onCancelBtnClick = function () {
    ItsPop.Close('pop2');
};