/* TQM2001_R01: 품질관리 ▶ 부적합관리 ▷ 부적합 판정등록 */
/* 불량창고 재고를 보고 판정(양품/불량/재작업)만 등록한다. 후처리는 다른 화면에서 한다. */

/// <reference path="../../Script/reference.js" />

/* 페이지 로드 시 수행 */
ItsPage.Load = function () {

    ItsGrid.Create('grid1', { isCheckBoxGrid: true }, [
        column.create('불량창고', 'WARENM', { width: 100, align: 'center' }),
        column.create('로트번호', 'LOTKEY', { width: 130, align: 'center' }),
        column.create('품목유형', 'ITEMCG', { width: 80, align: 'center', columnType: enumColumnTypes.combo, gpcd: 'DM100' }),
        column.create('품목코드', 'ITEMCD', { width: 90, align: 'center' }),
        column.create('품명', 'ITEMNM', { width: 150 }),
        column.create('규격', 'ITEMSPEC', { width: 90 }),
        column.create('공정', 'PRCNM', { width: 80, align: 'center' }),
        column.create('생산일자', 'PRDDATE', { width: 85, align: 'center' }),
        column.create('재고수량', 'LOTQTY', { width: 70, columnType: enumColumnTypes.number, decimalPrecision: 0 }),
        column.create('판정수량', 'JUDGEQTY', { width: 70, columnType: enumColumnTypes.number, decimalPrecision: 0 }),
        column.create('미판정수량', 'REMAINQTY', { width: 75, columnType: enumColumnTypes.number, decimalPrecision: 0 }),
        column.create('판정상태', 'JUDGESTT', { width: 70, align: 'center', columnType: enumColumnTypes.combo, gpcd: 'JUDGESTT' }),
        // 2026-12-07 로트의 마지막 재작업 (재작업 지정 → 현장 완료 → 판정 후 종료)
        column.create('재작업상태', 'REWORKSTT', { width: 85, align: 'center', columnType: enumColumnTypes.combo, gpcd: 'REWORKSTT' }),
        column.create('재작업수량', 'REWORKQTY', { width: 75, columnType: enumColumnTypes.number, decimalPrecision: 0 }),
        column.create('지정일', 'REWORKDATE', { width: 85, align: 'center' }),
        column.create('재작업 내용', 'REWORKDESC', { width: 150 }),
        column.create('완료일', 'DONEDATE', { width: 85, align: 'center' }),
        column.create('작업자', 'EMPNM_DONE', { width: 80, align: 'center' }),
        column.create('재작업키', 'REWORKKEY', { width: 80, hidden: true }),
        column.create('창고코드', 'WARECD', { width: 80, hidden: true }),
        column.create('품목ID', 'ITEMID', { width: 80, hidden: true }),
        column.split()
    ]);

    // 2026-12-07 재작업 지정 팝업: 로트별 재작업수량 (기본 = 미판정수량)
    ItsGrid.Create('grid3', {}, [
        column.create('로트번호', 'LOTKEY', { width: 130, align: 'center' }),
        column.create('품목코드', 'ITEMCD', { width: 100, align: 'center' }),
        column.create('품명', 'ITEMNM', { width: 180 }),
        column.create('미판정수량', 'REMAINQTY', { width: 85, columnType: enumColumnTypes.number, decimalPrecision: 0 }),
        column.create('재작업수량', 'REWORKQTY', { width: 85, columnType: enumColumnTypes.number, decimalPrecision: 0, readOnly: false }),
        column.create('창고코드', 'WARECD', { width: 80, hidden: true }),
        column.split()
    ]);

    // 판정일자의 판정이력 (2026-12-01 로트별 → 판정일자별, 어느 로트·품목인지 컬럼 추가)
    ItsGrid.Create('grid2', { isCheckBoxGrid: true }, [
        column.create('삭제', 'DEL_ROW', { width: 50, columnType: enumColumnTypes.button, iconCls: 'fa-trash' }),
        column.create('판정키', 'JUDGEKEY', { width: 80, hidden: true }),
        column.create('불량창고', 'WARENM', { width: 100, align: 'center' }),
        column.create('로트번호', 'LOTKEY', { width: 130, align: 'center' }),
        column.create('품목코드', 'ITEMCD', { width: 90, align: 'center' }),
        column.create('품명', 'ITEMNM', { width: 150 }),
        column.create('규격', 'ITEMSPEC', { width: 90 }),
        column.create('창고코드', 'WARECD', { width: 80, hidden: true }),
        column.create('품목ID', 'ITEMID', { width: 80, hidden: true }),
        column.create('판정일자', 'JUDGEDATE', { width: 90, align: 'center', columnType: enumColumnTypes.date, readOnly: false }),
        column.create('판정유형', 'JUDGETP', { width: 80, align: 'center', columnType: enumColumnTypes.combo, gpcd: 'JUDGETP', readOnly: false }),
        column.create('불량구분', 'JUDGEBADTP', { width: 80, align: 'center', columnType: enumColumnTypes.combo, gpcd: 'JUDGEBADTP', readOnly: false }),
        column.create('외주처코드', 'OSCCUSTCD', { width: 90, align: 'center', columnType: enumColumnTypes.find, gpcd: 'CUSTCD_OSC', readOnly: false }),
        column.create('외주처명', 'OSCCUSTNM', { width: 120 }),
        column.create('불량코드', 'BADCD', { width: 90, align: 'center', columnType: enumColumnTypes.find, gpcd: 'BADCD', readOnly: false }),
        column.create('불량명', 'BADNM', { width: 120 }),
        column.create('판정수량', 'JUDGEQTY', { width: 70, columnType: enumColumnTypes.number, decimalPrecision: 0, readOnly: false }),
        column.create('판정자코드', 'EMPCD', { width: 80, align: 'center', columnType: enumColumnTypes.find, gpcd: 'EMPCD', readOnly: false }),
        column.create('판정자명', 'EMPNM', { width: 80, align: 'center' }),
        column.create('비고', 'REMARK', { width: 150, readOnly: false }),
        column.create('재작업 후', 'REWORKYN', { width: 70, columnType: enumColumnTypes.check }),   // 2026-12-07 재작업 완료 로트를 판정한 것
        column.create('후처리', 'PROCYN', { width: 55, columnType: enumColumnTypes.check }),
        column.split()
    ]);

    // 삭제 버튼은 저장 전 추가 행에만 표시
    ItsGrid.Get('grid2').formatItem.addHandler(function (s, e) {
        if (e.panel == s.cells && s.columns[e.col].binding == 'DEL_ROW' && ItsGrid.GetValue('grid2', e.row, 'JUDGEKEY') != '') {
            e.cell.innerHTML = '';
        }
    });

    ItsCombo.SetValue('cmb_FACTORYCD', '07');   // 공장 기본값 (onChanged 로 품목 find 법인·공장도 들어감)
    // 판정기간 기본값: 오늘 ~ 오늘
    ItsDateRange.SetValueFrom('dr_JUDGEDATE', ItsHelper.GetYearMonthDay());
    ItsDateRange.SetValueTo('dr_JUDGEDATE', ItsHelper.GetYearMonthDay());
};

/* 판정기간을 바꾸면 그 기간의 판정이력을 다시 조회 */
ItsDateRange.Event('dr_JUDGEDATE').onChanged = function () {
    SearchJudge();
};

/* 공장이 정해지면 품목 find 에 법인(REF01)·공장(REF03) 넣기. 법인코드는 공장 콤보 목록 줄의 REF01(DC_COMBO FACTORYCD) */
ItsCombo.Event('cmb_FACTORYCD').onChanged = function (value) {
    var companycd = $('#cmb_FACTORYCD').siblings('ul').children('li').filter('[data-value="' + value + '"]').attr('data-ref01');
    if (companycd == undefined || companycd == 'undefined') companycd = '';
    ItsFind.SetRef01('find_ITEMID', companycd);
    ItsFind.SetRef03('find_ITEMID', value);
};

/* 조회: 위 불량재고 + 아래 판정기간의 판정이력 */
ItsButton.EventSearch = function () {
    var maria = new ItsMaria('TQM2001_R01', 'LIST_LOT');
    maria.AddPanel('sdiv1');
    maria.CallProc();
    if (maria.isError) {
        maria.ShowErrMsg();
        return;
    }
    ItsGrid.SetStore('grid1', maria.store);
    ItsGrid.Get('grid1').autoSizeColumns();
    ItsMsg.Toast(ItsMsg.CommonMsg.SearchComplete(maria.store.Length()));

    SearchJudge();
};

/* 판정기간의 판정이력 조회 (로트 상관없이) */
function SearchJudge() {
    var maria = new ItsMaria('TQM2001_R01', 'LIST_JUDGE');
    maria.AddParam('JUDGEDATE', ItsDateRange.GetValueFrom('dr_JUDGEDATE'));
    maria.AddParam('JUDGEEDATE', ItsDateRange.GetValueTo('dr_JUDGEDATE'));
    maria.CallProc();
    if (maria.isError) {
        maria.ShowErrMsg();
        return;
    }
    ItsGrid.SetStore('grid2', maria.store.YnToBool('PROCYN').YnToBool('REWORKYN'));
}

/* 2026-12-07 [재작업 지정] → 위에서 체크한 불량재고(체크가 없으면 선택한 줄)로 지정 팝업
   판정이력은 만들지 않고 재작업 대상으로 표시만 한다. 현장(불량 양품전환)이 재공불량창고만 보므로 재공불량창고 로트만 */
ItsButton.Event('btn_REWORK').onClick = function () {
    if (ItsGrid.Length('grid1') == 0) {
        ItsMsg.Alert('불량재고를 먼저 조회하세요.');
        return;
    }

    var LOTROWS = [];
    for (var i = 0; i < ItsGrid.Length('grid1'); i++) {
        if (ItsGrid.IsChecked('grid1', i)) LOTROWS.push(i);
    }
    if (LOTROWS.length == 0) LOTROWS.push(ItsGrid.GetCurrentIndex('grid1'));

    var ROWS = [];
    for (var i = 0; i < LOTROWS.length; i++) {
        var LOT = ItsGrid.GetRowData('grid1', LOTROWS[i]);
        if (LOT.WARECD != '04S130_N') {
            ItsMsg.Alert('[' + LOT.LOTKEY + '] 재작업은 재공불량창고 로트만 지정할 수 있습니다.');
            return;
        }
        if (LOT.REWORKSTT == 'R' || LOT.REWORKSTT == 'D') {
            ItsMsg.Alert('[' + LOT.LOTKEY + '] 이미 재작업 중인 로트입니다.');
            return;
        }
        if (LOT.REMAINQTY <= 0) {
            ItsMsg.Alert('[' + LOT.LOTKEY + '] 미판정수량이 없습니다.');
            return;
        }
        ROWS.push({ LOTKEY: LOT.LOTKEY, WARECD: LOT.WARECD, ITEMCD: LOT.ITEMCD, ITEMNM: LOT.ITEMNM, REMAINQTY: LOT.REMAINQTY, REWORKQTY: LOT.REMAINQTY });
    }

    var store = new Store();
    store.data = ROWS;
    ItsGrid.SetStore('grid3', store);

    ItsDate.SetValue('pop2_date_REWORKDATE', ItsHelper.GetYearMonthDay());
    ItsFind.SetValue('pop2_find_EMPCD', ItsPage.EMPCD);
    ItsText.SetValue('pop2_txt_REWORKDESC', '');
    ItsPop.Open('pop2');
};

/* 재작업 지정 팝업 [지정] */
ItsButton.Event('btn_REWORK_SAVE').onClick = function () {
    ItsGrid.FinishEditing('grid3');

    if (ItsHelper.ToString(ItsDate.GetValue('pop2_date_REWORKDATE')) == '') {
        ItsMsg.Alert('지정일자를 입력하세요.');
        return;
    }
    if (ItsHelper.ToString(ItsFind.GetValue('pop2_find_EMPCD')) == '') {
        ItsMsg.Alert('지정자를 선택하세요.');
        return;
    }

    var maria = new ItsMaria('TQM2001_R01', 'SAVE_REWORK');
    maria.AddParam('REWORKDATE', ItsDate.GetValue('pop2_date_REWORKDATE'));
    maria.AddParam('EMPCD', ItsFind.GetValue('pop2_find_EMPCD'));
    maria.AddParam('REWORKDESC', ItsHelper.ToString(ItsText.GetValue('pop2_txt_REWORKDESC')).trim());

    var CNT = ItsGrid.Length('grid3');
    for (var i = 0; i < CNT; i++) {
        var ROW = ItsGrid.GetRowData('grid3', i);
        if (!(ROW.REWORKQTY > 0)) {
            ItsMsg.Alert('[' + ROW.LOTKEY + '] 재작업수량을 입력하세요.');
            return;
        }
        if (ROW.REWORKQTY > ROW.REMAINQTY) {
            ItsMsg.Alert('[' + ROW.LOTKEY + '] 재작업수량이 미판정수량을 넘습니다.');
            return;
        }
        maria.AddList('LOTKEY_LIST', ROW.LOTKEY);
        maria.AddList('WARECD_LIST', ROW.WARECD);
        maria.AddList('REWORKQTY_LIST', ROW.REWORKQTY);
    }

    ItsMsg.Confirm(CNT + '건을 재작업 대상으로 지정하시겠습니까?', function () {
        maria.CallProc();
        if (maria.isError) {
            maria.ShowErrMsg();
            return;
        }
        ItsPop.Close('pop2');
        ItsMsg.Toast(ItsMsg.CommonMsg.SaveComplete(CNT));
        ItsButton.EventSearch();
    });
};

/* 2026-12-07 [지정 취소] → 위에서 체크한 재작업 대상 로트 (현장 완료 전만) */
ItsButton.Event('btn_REWORK_CANCEL').onClick = function () {
    var maria = new ItsMaria('TQM2001_R01', 'CANCEL_REWORK');
    var CNT = 0;

    for (var i = 0; i < ItsGrid.Length('grid1'); i++) {
        if (!ItsGrid.IsChecked('grid1', i)) continue;

        var LOT = ItsGrid.GetRowData('grid1', i);
        if (LOT.REWORKSTT != 'R') {
            ItsMsg.Alert('[' + LOT.LOTKEY + '] 재작업 대상인 로트만 지정 취소할 수 있습니다.\n(현장에서 완료한 로트는 현장 화면에서 완료 취소를 먼저 하세요.)');
            return;
        }
        maria.AddList('REWORKKEY_LIST', LOT.REWORKKEY);
        CNT++;
    }

    if (CNT == 0) {
        ItsMsg.Alert('지정 취소할 로트를 체크하세요.');
        return;
    }

    ItsMsg.Confirm(CNT + '건의 재작업 지정을 취소하시겠습니까?', function () {
        maria.CallProc();
        if (maria.isError) {
            maria.ShowErrMsg();
            return;
        }
        ItsMsg.Toast(ItsMsg.CommonMsg.DeleteComplete(CNT));
        ItsButton.EventSearch();
    });
};

/* 추가: 위에서 체크한 불량재고마다 판정 한 줄씩 추가 (체크가 없으면 선택한 불량재고 한 줄)
   판정일자는 오늘, 판정수량은 미판정수량으로 채움 */
ItsButton.EventAdd = function () {
    if (ItsGrid.Length('grid1') == 0) {
        ItsMsg.Alert('불량재고를 먼저 조회하세요.');
        return;
    }

    var LOTROWS = [];
    for (var i = 0; i < ItsGrid.Length('grid1'); i++) {
        if (ItsGrid.IsChecked('grid1', i)) LOTROWS.push(i);
    }
    if (LOTROWS.length == 0) LOTROWS.push(ItsGrid.GetCurrentIndex('grid1'));

    for (var i = 0; i < LOTROWS.length; i++) {
        if (ItsGrid.GetValue('grid1', LOTROWS[i], 'REMAINQTY') <= 0) {
            ItsMsg.Alert('[' + ItsGrid.GetValue('grid1', LOTROWS[i], 'LOTKEY') + '] 미판정수량이 없습니다. 기존 판정의 수량을 고치거나 삭제하세요.');
            return;
        }
        // 2026-12-07 재작업 대상 로트는 현장 완료 전에 판정하지 않는다 (프로시저도 막음)
        if (ItsGrid.GetValue('grid1', LOTROWS[i], 'REWORKSTT') == 'R') {
            ItsMsg.Alert('[' + ItsGrid.GetValue('grid1', LOTROWS[i], 'LOTKEY') + '] 재작업 대상 로트입니다. 현장에서 재작업 완료한 뒤 판정하거나 [지정 취소] 를 먼저 하세요.');
            return;
        }
    }

    // 판정자 기본값: 로그인 사원
    var maria = new ItsMaria('TQM2001_R01', 'INFO_EMP');
    maria.AddParam('EMPCD', ItsPage.EMPCD);
    maria.CallProc();
    if (maria.isError) {
        maria.ShowErrMsg();
        return;
    }

    var EMPNM = maria.store.Length() > 0 ? maria.store.GetValue(0, 'EMPNM') : '';

    for (var i = 0; i < LOTROWS.length; i++) {
        var LOT = ItsGrid.GetRowData('grid1', LOTROWS[i]);
        ItsGrid.AddRow('grid2', ItsGrid.Length('grid2'), {
            isRowCheck: true,
            JUDGEKEY: '',
            WARECD: LOT.WARECD,
            WARENM: LOT.WARENM,
            LOTKEY: LOT.LOTKEY,
            ITEMID: LOT.ITEMID,
            ITEMCD: LOT.ITEMCD,
            ITEMNM: LOT.ITEMNM,
            ITEMSPEC: LOT.ITEMSPEC,
            JUDGEDATE: ItsHelper.GetYearMonthDay(),
            JUDGETP: '',
            JUDGEBADTP: '',
            OSCCUSTCD: '',
            OSCCUSTNM: '',
            BADCD: '',
            BADNM: '',
            JUDGEQTY: LOT.REMAINQTY,
            EMPCD: ItsPage.EMPCD,
            EMPNM: EMPNM,
            REMARK: '',
            PROCYN: false
        });
    }
};

/* 여러 줄에 같은 판정 내용을 넣을 때는 그리드 복사·붙여넣기(Ctrl+C / Ctrl+V)를 쓴다 (2026-12-01 [일괄적용] 버튼 삭제, 사용자 지시) */

/* 판정자코드 칸 더블클릭·Enter → 사원 찾기 팝업, 발생내용코드 칸 → 폐기 불량코드 찾기 팝업
   외주처코드 칸 → 외주처 찾기 팝업 (불량구분이 외주일 때만) */
ItsGrid.Event('grid2').onDoubleClick = function (rowIndex, field) {
    ItsGrid.Event('grid2').onKeydownEnter(rowIndex, field);
};

ItsGrid.Event('grid2').onKeydownEnter = function (rowIndex, field) {
    if (field == 'EMPCD') {
        ItsPop.OpenFindCOM({ gpcd: 'EMPCD', keyword: ItsGrid.GetValue('grid2', rowIndex, field) }, function (res) {
            ItsGrid.SetValue('grid2', rowIndex, 'EMPCD', res['CODE']);
            ItsGrid.SetValue('grid2', rowIndex, 'EMPNM', res['NAME']);
            ItsGrid.CheckRow('grid2', rowIndex);
        });
    } else if (field == 'BADCD') {
        // 2026-12-09 판정유형이 불량일 때만 불량코드를 고른다 (양품전환 등에 불량코드가 같이 등록되는 것 방지)
        if (ItsGrid.GetValue('grid2', rowIndex, 'JUDGETP') != 'BAD') {
            ItsMsg.Alert('판정유형이 불량일 때만 불량코드를 선택합니다.');
            return;
        }
        // 발생내용: 대분류(QM210)가 폐기(QM210I210N)인 불량코드만
        ItsPop.OpenFindCOM({ gpcd: 'BADCD', ref01: '07', ref02: 'QM210I210N', keyword: ItsGrid.GetValue('grid2', rowIndex, field) }, function (res) {
            ItsGrid.SetValue('grid2', rowIndex, 'BADCD', res['CODE']);
            ItsGrid.SetValue('grid2', rowIndex, 'BADNM', res['NAME']);
            ItsGrid.CheckRow('grid2', rowIndex);
        });
    } else if (field == 'OSCCUSTCD') {
        // 2026-12-17 판정유형이 불량이 아니면 외주처도 고르지 않는다
        if (ItsGrid.GetValue('grid2', rowIndex, 'JUDGETP') != 'BAD') {
            ItsMsg.Alert('판정유형이 불량일 때만 외주처를 선택합니다.');
            return;
        }
        if (ItsGrid.GetValue('grid2', rowIndex, 'JUDGEBADTP') != 'OSC') {
            ItsMsg.Alert('불량구분이 외주일 때만 외주처를 선택합니다.');
            return;
        }
        ItsPop.OpenFindCOM({ gpcd: 'CUSTCD_OSC', keyword: ItsGrid.GetValue('grid2', rowIndex, field) }, function (res) {
            ItsGrid.SetValue('grid2', rowIndex, 'OSCCUSTCD', res['CODE']);
            ItsGrid.SetValue('grid2', rowIndex, 'OSCCUSTNM', res['NAME']);
            ItsGrid.CheckRow('grid2', rowIndex);
        });
    }
};

/* 2026-12-09 불량코드 칸은 판정유형이 불량일 때만 입력할 수 있다 (편집을 시작하지 못하게 막는다)
   2026-12-17 불량구분·외주처코드도 같게 (양품전환 등에 불량 정보가 같이 등록되는 것 방지). 외주처코드는 불량구분이 외주일 때만 */
ItsGrid.Event('grid2').onBeginningEdit = function (rowIndex, field) {
    if ((field == 'BADCD' || field == 'JUDGEBADTP' || field == 'OSCCUSTCD')
        && ItsGrid.GetValue('grid2', rowIndex, 'JUDGETP') != 'BAD') {
        throw '';
    }
    if (field == 'OSCCUSTCD' && ItsGrid.GetValue('grid2', rowIndex, 'JUDGEBADTP') != 'OSC') {
        throw '';
    }
};

/* 판정자코드·발생내용코드·외주처코드를 지우면 이름도 지움, 불량구분이 외주가 아니게 되면 외주처를 지움 */
ItsGrid.Event('grid2').onChanged = function (rowIndex, field, newValue) {
    // 2026-12-09 판정유형이 불량이 아니게 되면 불량코드를 지운다 (2026-12-17 불량구분·외주처도 지움)
    if (field == 'JUDGETP') {
        if (newValue != 'BAD') {
            ItsGrid.SetValue('grid2', rowIndex, 'BADCD', '');
            ItsGrid.SetValue('grid2', rowIndex, 'BADNM', '');
            ItsGrid.SetValue('grid2', rowIndex, 'JUDGEBADTP', '');
            ItsGrid.SetValue('grid2', rowIndex, 'OSCCUSTCD', '');
            ItsGrid.SetValue('grid2', rowIndex, 'OSCCUSTNM', '');
        }
        return;
    }

    if (field == 'JUDGEBADTP') {
        if (newValue != 'OSC') {
            ItsGrid.SetValue('grid2', rowIndex, 'OSCCUSTCD', '');
            ItsGrid.SetValue('grid2', rowIndex, 'OSCCUSTNM', '');
        }
        return;
    }

    if (newValue != undefined && newValue != '') return;

    if (field == 'OSCCUSTCD') {
        ItsGrid.SetValue('grid2', rowIndex, 'OSCCUSTNM', '');
    } else if (field == 'EMPCD') {
        ItsGrid.SetValue('grid2', rowIndex, 'EMPNM', '');
    } else if (field == 'BADCD') {
        ItsGrid.SetValue('grid2', rowIndex, 'BADNM', '');
    }
};

/* 저장: 체크된 판정(새로 추가하거나 고친 줄)을 한 번에 저장. 줄마다 로트가 다를 수 있다 (여러 로트 일괄판정 포함) */
ItsButton.EventSave = function () {
    ItsGrid.FinishEditing('grid2');

    var maria = new ItsMaria('TQM2001_R01', 'SAVE_JUDGE');

    var SAVECNT = 0;
    for (var i = 0; i < ItsGrid.Length('grid2'); i++) {
        if (ItsGrid.IsChecked('grid2', i)) {
            var ROWDATA = ItsGrid.GetRowData('grid2', i);
            maria.AddList('LOTKEY_LIST', ROWDATA.LOTKEY);
            maria.AddList('WARECD_LIST', ROWDATA.WARECD);
            maria.AddList('JUDGEKEY_LIST', ROWDATA.JUDGEKEY);
            maria.AddList('JUDGEDATE_LIST', ROWDATA.JUDGEDATE);
            maria.AddList('JUDGETP_LIST', ROWDATA.JUDGETP);
            maria.AddList('JUDGEBADTP_LIST', ROWDATA.JUDGEBADTP);
            maria.AddList('BADCD_LIST', ROWDATA.BADCD);
            maria.AddList('OSCCUSTCD_LIST', ROWDATA.OSCCUSTCD);
            maria.AddList('JUDGEQTY_LIST', ROWDATA.JUDGEQTY);
            maria.AddList('EMPCD_LIST', ROWDATA.EMPCD);
            maria.AddList('REMARK_LIST', ROWDATA.REMARK);
            SAVECNT++;
        }
    }

    if (SAVECNT == 0) {
        ItsMsg.Alert('저장할 판정이 없습니다.');
        return;
    }

    ItsMsg.Confirm('저장하시겠습니까?', function () {
        maria.CallProc();
        if (maria.isError) {
            maria.ShowErrMsg();
            return;
        }
        ItsMsg.Toast(ItsMsg.CommonMsg.SaveComplete(SAVECNT));
        ItsButton.EventSearch();   // 위 불량재고(판정수량·상태)와 아래 판정일자 이력 다시 조회
        // 공정이동표는 저장할 때 묻지 않고, 필요하면 [공정이동표 출력] 버튼으로 출력한다 (2026-11-26 사용자 지시)
    });
};

/* [공정이동표 출력] → grid2 에 체크한 판정 (체크가 없으면 선택한 줄) */
ItsButton.Event('btn_PRINT_MOVE').onClick = function () {
    ItsGrid.FinishEditing('grid2');

    var JUDGEKEYS = '';
    for (var i = 0; i < ItsGrid.Length('grid2'); i++) {
        if (!ItsGrid.IsChecked('grid2', i)) continue;

        if (!ItsGrid.GetValue('grid2', i, 'JUDGEKEY')) {
            ItsMsg.Alert('저장하지 않은 판정이 있습니다. 먼저 저장하세요.');
            return;
        }
        JUDGEKEYS += (JUDGEKEYS == '' ? '' : ',') + ItsGrid.GetValue('grid2', i, 'JUDGEKEY');
    }

    if (JUDGEKEYS == '') {
        var ROW = ItsGrid.GetCurrentIndex('grid2');
        if (ItsGrid.Length('grid2') == 0 || ROW < 0) {
            ItsMsg.Alert('출력할 판정을 선택하세요.');
            return;
        }
        if (!ItsGrid.GetValue('grid2', ROW, 'JUDGEKEY')) {
            ItsMsg.Alert('저장하지 않은 판정입니다. 먼저 저장하세요.');
            return;
        }
        JUDGEKEYS = ItsGrid.GetValue('grid2', ROW, 'JUDGEKEY');
    }

    PrintMove(JUDGEKEYS);
};

/* 공정이동표 출력 (판정 1건에 1장, 리포트 TQM2001.exe R01). JUDGEKEYS = 판정키 쉼표 구분 */
function PrintMove(JUDGEKEYS) {
    var rpt = new ItsXtraRpt('TQM2001_R01');
    rpt.AddParam('JUDGEKEYS', JUDGEKEYS);
    rpt.AddParam('EMPCD', ItsPage.EMPCD);
    rpt.CallPop();
    if (rpt.isError) {
        ItsMsg.Alert(rpt.errMessage);
    }
}

/* 삭제 컬럼: 저장 전 추가 행을 화면에서 삭제 (정렬·필터 상태에서도 누른 행을 찾도록 원본 순번 사용) */
ItsGrid.Event('grid2').onButtonClick = function (rowIndex, field) {
    if (field == 'DEL_ROW') {
        ItsGrid.RemoveRow('grid2', ItsGrid.GetStore('grid2').indexOf(ItsGrid.Get('grid2').rows[rowIndex].dataItem));
    }
};

/* 삭제: 체크된 판정 삭제 (저장 전 추가 행은 삭제 컬럼으로 지운다) */
/* 후처리 완료 판정(2026-12-07): 삭제 권한자(시스템관리 > 사용자ID관리 판정삭제권한)만, 삭제 사유 필수 → 사유 팝업
   재고(창고이동)는 불량창고로 되돌리고 폐기 기타출고는 ERP D 로 취소, ERP 마감된 판정일자·확정된 판정·클레임 등록된 건은 프로시저가 막는다 */
ItsButton.EventDelete = function () {
    var DELCNT = 0, PROCCNT = 0;
    for (var i = 0; i < ItsGrid.Length('grid2'); i++) {
        if (ItsGrid.IsChecked('grid2', i) && ItsGrid.GetValue('grid2', i, 'JUDGEKEY') != '') {
            DELCNT++;
            if (ItsGrid.GetValue('grid2', i, 'PROCYN') == true) PROCCNT++;
        }
    }

    if (DELCNT == 0) {
        ItsMsg.Alert('삭제할 판정을 선택하세요.');
        return;
    }

    // 후처리 완료 건이 하나라도 있으면 삭제 사유를 받는다
    if (PROCCNT > 0) {
        ItsPage.InitData('pdiv1');
        $('#pop1').height(170);   // Type="add" 팝업은 열 때마다 45px 씩 커지는 라이브러리 버그가 있어 되돌림
        ItsPop.Open('pop1');
        return;
    }

    DeleteJudge('');
};

ItsPop.Event('pop1').onAddBtnClick = function () {
    var REASON = ItsHelper.ToString(ItsText.GetValue('pop1_txt_DELREASON')).trim();
    if (REASON == '') {
        ItsMsg.Alert('삭제 사유를 입력하세요.');
        return;
    }
    DeleteJudge(REASON);
};

ItsPop.Event('pop1').onCancelBtnClick = function () {
    ItsPop.Close('pop1');
};

/* 체크한 판정 삭제 (REASON 은 후처리 완료 건이 있을 때만) */
function DeleteJudge(REASON) {
    var maria = new ItsMaria('TQM2001_R01', 'DELETE_JUDGE');
    maria.AddParam('DELREASON', REASON);

    var DELCNT = 0;
    for (var i = 0; i < ItsGrid.Length('grid2'); i++) {
        if (ItsGrid.IsChecked('grid2', i) && ItsGrid.GetValue('grid2', i, 'JUDGEKEY') != '') {
            maria.AddList('JUDGEKEY_LIST', ItsGrid.GetValue('grid2', i, 'JUDGEKEY'));
            DELCNT++;
        }
    }

    var msg = REASON == '' ? '선택한 판정을 삭제하시겠습니까?'
        : '후처리가 완료된 판정을 삭제하시겠습니까?\n(이동한 재고는 불량창고로 되돌아가고, 폐기 기타출고는 ERP에서 취소됩니다.)';

    ItsMsg.Confirm(msg, function () {
        maria.CallProc();
        if (maria.isError) {
            maria.ShowErrMsg();
            return;
        }
        if (REASON != '') ItsPop.Close('pop1');
        ItsMsg.Toast(ItsMsg.CommonMsg.DeleteComplete(DELCNT));
        ItsButton.EventSearch();
    });
}
