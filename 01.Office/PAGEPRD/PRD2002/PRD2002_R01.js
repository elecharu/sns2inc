/// <reference path="../../Script/reference.js" />

var selectedRstKey = '';   // 수정 중인 생산실적
var baseSumQty = 0;        // 수정 전 생산수량 (양품 + 불량)

/* 페이지 로드 */
ItsPage.Load = function () {
    // 생산실적 목록 (실적 1건 = 1줄)
    ItsGrid.Create('grid_RST', { isCheckBoxGrid: false, isSubTotalGrid: true }, [
        column.create('생산일자', 'WORKDATE', { width: 90, align: 'center' }),
        column.create('작업장', 'LINENM', { width: 90, align: 'center' }),
        column.create('공정', 'PRCNM', { width: 100, align: 'center' }),
        column.create('생산설비', 'EQMNM', { width: 120, align: 'center' }),
        column.create('품목코드', 'ITEMCD', { width: 120 }),
        column.create('품명', 'ITEMNM', { width: 200 }),
        column.create('규격', 'ITEMSPEC', { width: 120 }),
        column.create('양품수량', 'GOODQTY', { width: 80, columnType: enumColumnTypes.number, decimalPrecision: 0, groupType: enumGrouping.sum }),
        column.create('불량수량', 'BADQTY', { width: 80, columnType: enumColumnTypes.number, decimalPrecision: 0, groupType: enumGrouping.sum }),
        column.create('생산수량', 'PRODQTY', { width: 80, columnType: enumColumnTypes.number, decimalPrecision: 0, groupType: enumGrouping.sum }),
        column.create('실적로트', 'LOTKEY', { width: 140, align: 'center' }),
        column.create('실적시각', 'RSTTIME', { width: 130, align: 'center' }),
        column.create('작업자', 'EMPNM', { width: 150, align: 'center' }),
        column.split()
    ]);

    // 불량 (불량코드별 수량, 수정 가능)
    ItsGrid.Create('grid_BAD', { isCheckBoxGrid: true, isSubTotalGrid: true }, [
        column.create('불량명', 'BADCD', { width: 200, columnType: enumColumnTypes.combo, gpcd: 'BADCD', readOnly: false }),
        column.create('불량수량', 'BADQTY', { width: 100, columnType: enumColumnTypes.number, decimalPrecision: 0, readOnly: false, groupType: enumGrouping.sum }),
        column.split()
    ]);

    // 비가동 (수기 추가·수정 가능, 종료된 것만)
    ItsGrid.Create('grid_NON', { isCheckBoxGrid: true, isSubTotalGrid: true }, [
        column.create('비가동', 'NONCD', { width: 160, columnType: enumColumnTypes.combo, gpcd: 'NONCD', readOnly: false }),
        column.create('시작일시', 'NONSTIME', { width: 150, align: 'center', readOnly: false }),
        column.create('종료일시', 'NONETIME', { width: 150, align: 'center', readOnly: false }),
        column.create('시간(분)', 'NONMIN', { width: 80, columnType: enumColumnTypes.number, decimalPrecision: 0, groupType: enumGrouping.sum }),
        column.create('비가동키', 'PRDNONKEY', { width: 90, align: 'center', hidden: true }),
        column.split()
    ]);

    // 작업자 (조회만)
    ItsGrid.Create('grid_EMP', { isCheckBoxGrid: false, isSubTotalGrid: false }, [
        column.create('사번', 'EMPCD', { width: 120, align: 'center' }),
        column.create('작업자', 'EMPNM', { width: 160 }),
        column.split()
    ]);

    // 소요자재 (조회만)
    ItsGrid.Create('grid_USE', { isCheckBoxGrid: false, isSubTotalGrid: true }, [
        column.create('투입LotNo', 'USELOTKEY', { width: 150, align: 'center' }),
        column.create('품목코드', 'USEITEMCD', { width: 130 }),
        column.create('품명', 'USEITEMNM', { width: 200 }),
        column.create('사용수량', 'USEQTY', { width: 90, columnType: enumColumnTypes.number, decimalPrecision: 0, groupType: enumGrouping.sum }),
        column.split()
    ]);

    ItsDateRange.SetInitValueFrom('dateR_WORKDATE', ItsHelper.GetYearMonth() + '-01');
    ItsCombo.SetValue('cmb_FACTORYCD', '07');
};

/* 공장이 정해지면 품목 find 에 법인(REF01)·공장(REF03) 넣기 (PRD2001_S01 과 같음) */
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
    ClearDetail();

    var maria = new ItsMaria('PRD2002_R01', 'LIST_RST');
    maria.AddPanel('sdiv1');
    maria.CallProc();
    if (maria.isError) {
        maria.ShowErrMsg();
        return;
    }

    ItsGrid.SetStore('grid_RST', maria.store);
    ItsMsg.Toast(ItsMsg.CommonMsg.SearchComplete(maria.store.Length()));
};

/* 상세·수정 항목 비우기 */
function ClearDetail() {
    selectedRstKey = '';
    baseSumQty = 0;
    ItsGrid.Clear('grid_BAD');
    ItsGrid.Clear('grid_NON');
    ItsGrid.Clear('grid_EMP');
    ItsGrid.Clear('grid_USE');
    ItsDate.SetValue('date_WORKDATE', '');
    ItsNum.SetValue('num_GOODQTY', 0);
    ItsDisplay.SetValue('dsp_BADQTY', '');
    ItsDisplay.SetValue('dsp_SUMQTY', '');
}

/* 실적 선택: 수정 항목·불량·비가동·작업자·소요자재 조회 */
ItsGrid.Event('grid_RST').onSelect = function (rowIndex) {
    var maria = new ItsMaria('PRD2002_R01', 'LIST_DETAIL');
    maria.AddParam('PRDRSTKEY', ItsGrid.GetValue('grid_RST', rowIndex, 'PRDRSTKEY'));
    maria.CallProc();
    if (maria.isError) {
        maria.ShowErrMsg();
        return;
    }

    selectedRstKey = ItsGrid.GetValue('grid_RST', rowIndex, 'PRDRSTKEY');

    // 수정 항목 (생산설비 콤보는 이 실적의 작업장·공정 기준)
    var head = maria.store.FirstRecord();
    ItsDate.SetValue('date_WORKDATE', head.WORKDATE);
    ItsCombo.SetRef01('cmb_NEWEQMCD', head.LINECD);
    ItsCombo.SetRef02('cmb_NEWEQMCD', head.PRCCD);
    ItsCombo.SetValue('cmb_NEWEQMCD', head.EQMCD);
    baseSumQty = Number(head.SUMQTY) || 0;
    ItsNum.SetValue('num_GOODQTY', head.GOODQTY);
    ItsDisplay.SetValue('dsp_BADQTY', head.BADQTY);
    ItsDisplay.SetValue('dsp_SUMQTY', head.SUMQTY);

    ItsGrid.SetStore('grid_BAD', maria.storeExtend1);
    ItsGrid.SetStore('grid_NON', maria.storeExtend2);
    ItsGrid.SetStore('grid_EMP', maria.storeExtend3);
    ItsGrid.SetStore('grid_USE', maria.storeExtend4);
};

/* 불량 신규 / 삭제 (저장 때 한 번에 반영) */
ItsButton.Event('btn_BAD_ADD').onClick = function () {
    if (selectedRstKey == '') {
        ItsMsg.Alert('수정할 생산실적을 선택하세요.');
        return;
    }
    ItsGrid.AddRow('grid_BAD', ItsGrid.Length('grid_BAD'), { isRowCheck: false, BADCD: '', BADQTY: 0 });
};

ItsButton.Event('btn_BAD_DEL').onClick = function () {
    DeleteCheckedRows('grid_BAD');
};

/* 비가동 신규 / 삭제 */
ItsButton.Event('btn_NON_ADD').onClick = function () {
    if (selectedRstKey == '') {
        ItsMsg.Alert('수정할 생산실적을 선택하세요.');
        return;
    }
    ItsGrid.AddRow('grid_NON', ItsGrid.Length('grid_NON'), { isRowCheck: false, PRDNONKEY: '', NONCD: '', NONSTIME: '', NONETIME: '', NONMIN: 0 });
};

ItsButton.Event('btn_NON_DEL').onClick = function () {
    DeleteCheckedRows('grid_NON');
};

/* 체크한 줄 삭제 (아래에서부터 지움) */
function DeleteCheckedRows(gridId) {
    if (!ItsGrid.HasChecked(gridId)) {
        ItsMsg.Alert('삭제할 줄을 체크하세요.');
        return;
    }
    for (var i = ItsGrid.Length(gridId) - 1; i >= 0; i--) {
        if (ItsGrid.IsChecked(gridId, i)) {
            ItsGrid.RemoveRow(gridId, i);
        }
    }
    if (gridId == 'grid_BAD') {
        ChangeGoodByBad();
    }
}

/* 불량을 고치면 양품수량 = 기존 생산수량 - 불량합계 로 자동 전환 (양품+불량 = 기존 생산수량 유지) */
ItsGrid.Event('grid_BAD').onChanged = function (row, field) {
    ChangeGoodByBad();
};

ItsNum.Event('num_GOODQTY').onChanged = function () {
    ShowSum();
};

function ChangeGoodByBad() {
    var bad = 0;
    for (var i = 0; i < ItsGrid.Length('grid_BAD'); i++) {
        bad += Number(ItsGrid.GetValue('grid_BAD', i, 'BADQTY')) || 0;
    }
    ItsNum.SetValue('num_GOODQTY', Math.max(baseSumQty - bad, 0));
    ShowSum();
}

function ShowSum() {
    var bad = 0;
    for (var i = 0; i < ItsGrid.Length('grid_BAD'); i++) {
        bad += Number(ItsGrid.GetValue('grid_BAD', i, 'BADQTY')) || 0;
    }
    ItsDisplay.SetValue('dsp_BADQTY', bad);
    ItsDisplay.SetValue('dsp_SUMQTY', (Number(ItsNum.GetValue('num_GOODQTY')) || 0) + bad);
}

/* 저장: 작업일·설비·양품·불량·비가동을 한 번에 */
ItsButton.Event('btn_SAVE').onClick = function () {
    if (selectedRstKey == '') {
        ItsMsg.Alert('수정할 생산실적을 선택하세요.');
        return;
    }

    ItsGrid.FinishEditing('grid_BAD');
    ItsGrid.FinishEditing('grid_NON');

    for (var i = 0; i < ItsGrid.Length('grid_BAD'); i++) {
        if (ItsHelper.ToString(ItsGrid.GetValue('grid_BAD', i, 'BADCD')).trim() == '') {
            ItsMsg.Alert('불량명을 선택하세요.');
            return;
        }
    }
    for (var j = 0; j < ItsGrid.Length('grid_NON'); j++) {
        if (ItsHelper.ToString(ItsGrid.GetValue('grid_NON', j, 'NONCD')).trim() == '') {
            ItsMsg.Alert('비가동을 선택하세요.');
            return;
        }
    }

    ItsMsg.Confirm('수정한 내용을 저장하고 ERP 에 다시 송신합니다. 저장하시겠습니까?', function () {
        var maria = new ItsMaria('PRD2002_R01', 'SAVE_RST');
        maria.AddParam('PRDRSTKEY', selectedRstKey);
        maria.AddPanel('ddiv1');
        maria.AddListGrid('grid_BAD', false);
        maria.AddListGrid('grid_NON', false);
        maria.CallProc();
        if (maria.isError) {
            maria.ShowErrMsg();
            return;
        }

        ItsMsg.Toast(ItsMsg.CommonMsg.SaveComplete(1));
        var keep = selectedRstKey;
        ItsButton.EventSearch();
        for (var k = 0; k < ItsGrid.Length('grid_RST'); k++) {
            if (ItsGrid.GetValue('grid_RST', k, 'PRDRSTKEY') == keep) {
                ItsGrid.SelectRow('grid_RST', k);
                break;
            }
        }
    });
};
