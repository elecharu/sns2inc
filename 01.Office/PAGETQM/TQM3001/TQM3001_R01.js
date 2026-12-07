/* TQM3001_R01: 품질관리 ▶ 협력사 클레임등록 */
/* 협력사(귀책처) × 발생월로 클레임 1건. 품목 수량은 그 달 불량 판정에서 채우고, 단가·제반비용은 사람이 입력한다. */
/* 2026-12-07 CLAIM 엑셀 양식 기준: 적용단가(판매>제조>입고) → 불량금액, 제반비용 산출표(8줄) 총합계를 품번 수량 비율로 배분 → 예정금액,
   이의제기(신청금액·기준단가·분담률·인정수량) → 인정금액·확정금액. 화면 계산(Recalc)은 프로시저 TQM3001_R01 SAVE 와 같은 식이다. */

var IsApproved = false;   // 선택한 협력사의 클레임이 승인된 상태인지
var IsRecalc = false;   // Recalc 가 칸 값을 넣는 동안 onChanged 가 다시 Recalc 를 부르지 않게

/// <reference path="../../Script/reference.js" />

/* 페이지 로드 시 수행 */
ItsPage.Load = function () {

    // 체크한 협력사들의 클레임통보서를 한 번에 출력한다
    ItsGrid.Create('grid1', { isCheckBoxGrid: true }, [
        column.create('협력사', 'CUSTNM', { width: 100, align: 'center' }),
        column.create('불량수량', 'BADQTY', { width: 70, columnType: enumColumnTypes.number, decimalPrecision: 0 }),
        column.create('등록', 'SAVEYN', { width: 45, columnType: enumColumnTypes.check }),
        column.create('문서번호', 'CLAIMKEY', { width: 110, align: 'center' }),  // 클레임키 = 문서번호
        column.create('예정일자', 'PLANDATE', { width: 85, align: 'center' }),
        column.create('손실비용', 'TOTAMT', { width: 90, columnType: enumColumnTypes.number, decimalPrecision: 0 }),
        column.create('승인자', 'APRVEMPNM', { width: 70, align: 'center' }),
        column.create('승인일시', 'APRVTIME', { width: 110, align: 'center' }),   // 승인된 클레임은 수정·삭제 불가
        column.create('발생월', 'CLAIMMONTH', { width: 70, hidden: true }),
        column.create('귀책처코드', 'CUSTCD', { width: 80, hidden: true }),
        column.split()
    ]);

    ItsGrid.Create('grid2', { isCheckBoxGrid: false }, [
        column.create('품목ID', 'ITEMID', { width: 70, align: 'center', hidden: true }),
        column.create('발생품번', 'ITEMCD', { width: 120 }),
        column.create('발생품명', 'ITEMNM', { width: 200 }),
        column.create('발생내용', 'BADCONT', { width: 180, readOnly: false }),
        // 청구수량 = 판정수량 (처음 조회할 때 발생월 판정수량 합으로 채워지고, 저장한 뒤엔 저장한 값). 고칠 수 없음
        column.create('수량(EA)', 'CLAIMQTY', { width: 65, columnType: enumColumnTypes.number, decimalPrecision: 0 }),
        // 단가는 입고·제조·판매 중 값이 있는 것을 쓴다: 적용단가 = 판매 > 제조 > 입고
        column.create('입고단가', 'INPRICE', { width: 75, columnType: enumColumnTypes.number, decimalPrecision: 2, readOnly: false }),
        column.create('제조단가', 'MFGPRICE', { width: 75, columnType: enumColumnTypes.number, decimalPrecision: 2, readOnly: false }),
        column.create('판매단가', 'SALEPRICE', { width: 75, columnType: enumColumnTypes.number, decimalPrecision: 2, readOnly: false }),
        column.create('적용단가', 'APPLYPRICE', { width: 75, columnType: enumColumnTypes.number, decimalPrecision: 2 }),
        column.create('불량금액', 'BADAMT', { width: 90, columnType: enumColumnTypes.number, decimalPrecision: 0 }),
        column.create('제반비용', 'ETCAMT', { width: 80, columnType: enumColumnTypes.number, decimalPrecision: 0 }),   // 산출표 총합계 배분
        column.create('예정금액', 'CLAIMAMT', { width: 95, columnType: enumColumnTypes.number, decimalPrecision: 0 }),
        // 이의제기·확정
        column.create('신청금액', 'OBJAMT', { width: 90, columnType: enumColumnTypes.number, decimalPrecision: 0, readOnly: false }),
        column.create('기준단가', 'BASEPRICE', { width: 80, columnType: enumColumnTypes.number, decimalPrecision: 2, readOnly: false }),   // 0 이면 적용단가
        column.create('분담률(%)', 'SHARERATE', { width: 75, columnType: enumColumnTypes.number, decimalPrecision: 2, readOnly: false }),
        column.create('인정수량', 'ACPTQTY', { width: 75, columnType: enumColumnTypes.number, decimalPrecision: 0, readOnly: false }),
        column.create('인정금액', 'ACPTAMT', { width: 90, columnType: enumColumnTypes.number, decimalPrecision: 0 }),
        column.create('확정금액', 'CONFAMT', { width: 90, columnType: enumColumnTypes.number, decimalPrecision: 0 }),
        column.create('비고', 'REMARK', { width: 150, readOnly: false }),
        column.split()
    ]);

    // 제반비용 산출표 8줄: 시간/수량·인원/비율·단가 입력. 항목명·산출기준은 프로시저(LIST_COST)가 준다
    ItsGrid.Create('grid3', { isCheckBoxGrid: false }, [
        column.create('순번', 'COSTSEQ', { width: 40, align: 'center', hidden: true }),
        column.create('항목', 'COSTNM', { width: 140 }),
        column.create('산출기준', 'BASIS', { width: 200 }),
        column.create('시간/수량', 'QTY', { width: 80, columnType: enumColumnTypes.number, decimalPrecision: 2, readOnly: false }),
        column.create('인원/비율(%)', 'RATIO', { width: 90, columnType: enumColumnTypes.number, decimalPrecision: 2, readOnly: false }),
        column.create('단가', 'PRICE', { width: 90, columnType: enumColumnTypes.number, decimalPrecision: 2, readOnly: false }),   // 1·2·4·5번은 임율로 자동
        column.create('금액', 'AMT', { width: 100, columnType: enumColumnTypes.number, decimalPrecision: 0 }),
        column.split()
    ]);

    ItsFind.SetValue('find_APRVEMP', ItsPage.EMPCD);   // 승인자 기본값: 로그인 사원

    // 승인된 클레임은 이의제기·확정 칸만 고칠 수 있다 (저장 버튼 하나, 승인된 건은 이의제기·확정 내용만 저장)
    var OBJ_FIELDS = ['OBJAMT', 'BASEPRICE', 'SHARERATE', 'ACPTQTY'];
    ItsGrid.Get('grid2').beginningEdit.addHandler(function (grid, e) {
        if (IsApproved && OBJ_FIELDS.indexOf(grid.columns[e.col].binding) < 0) e.cancel = true;
    });
    ItsGrid.Get('grid2').pastingCell.addHandler(function (grid, e) {
        if (IsApproved && OBJ_FIELDS.indexOf(grid.columns[e.col].binding) < 0) e.cancel = true;
    });
    ItsGrid.Get('grid3').beginningEdit.addHandler(function (grid, e) {
        if (IsApproved) e.cancel = true;
    });
    ItsGrid.Get('grid3').pastingCell.addHandler(function (grid, e) {
        if (IsApproved) e.cancel = true;
    });
};

/* 승인: 체크한 협력사들의 저장된 클레임을 승인자로 승인 (저장 안 된 클레임이 있으면 프로시저가 막는다) */
ItsButton.Event('btn_APPROVE').onClick = function () {
    var APRVEMP = ItsFind.GetValue('find_APRVEMP');
    if (APRVEMP == '') {
        ItsMsg.Alert('승인자를 선택하세요.');
        return;
    }
    if (!ItsGrid.HasChecked('grid1')) {
        ItsMsg.Alert('승인할 협력사를 체크하세요.');
        return;
    }

    var maria = new ItsMaria('TQM3001_R01', 'APPROVE');
    maria.AddParam('SMONTH', ItsGrid.GetValue('grid1', 0, 'CLAIMMONTH'));   // 목록은 한 발생월
    maria.AddParam('APRVEMP', APRVEMP);
    var cnt = 0;
    for (var i = 0; i < ItsGrid.Length('grid1'); i++) {
        if (!ItsGrid.IsChecked('grid1', i)) continue;
        maria.AddList('CUSTCD_LIST', ItsGrid.GetValue('grid1', i, 'CUSTCD'));
        cnt++;
    }

    ItsMsg.Confirm(cnt + '건을 승인하시겠습니까?', function () {
        maria.CallProc();
        if (maria.isError) {
            maria.ShowErrMsg();
            return;
        }
        ItsMsg.Toast(cnt + '건 승인 되었습니다.');
        ItsButton.EventSearch();
    });
};

/* 승인취소: 체크한 협력사들의 클레임 승인자·승인일시를 비운다 (승인 안 된 클레임이 있으면 프로시저가 막는다) */
ItsButton.Event('btn_APPROVE_CANCEL').onClick = function () {
    if (!ItsGrid.HasChecked('grid1')) {
        ItsMsg.Alert('승인취소할 협력사를 체크하세요.');
        return;
    }

    var maria = new ItsMaria('TQM3001_R01', 'APPROVE_CANCEL');
    maria.AddParam('SMONTH', ItsGrid.GetValue('grid1', 0, 'CLAIMMONTH'));
    var cnt = 0;
    for (var i = 0; i < ItsGrid.Length('grid1'); i++) {
        if (!ItsGrid.IsChecked('grid1', i)) continue;
        maria.AddList('CUSTCD_LIST', ItsGrid.GetValue('grid1', i, 'CUSTCD'));
        cnt++;
    }

    ItsMsg.Confirm(cnt + '건을 승인취소하시겠습니까?', function () {
        maria.CallProc();
        if (maria.isError) {
            maria.ShowErrMsg();
            return;
        }
        ItsMsg.Toast(cnt + '건 승인취소 되었습니다.');
        ItsButton.EventSearch();
    });
};

/* 조회: 발생월 협력사 목록 */
ItsButton.EventSearch = function () {
    ClearClaim();

    var maria = new ItsMaria('TQM3001_R01', 'LIST');
    maria.AddPanel('sdiv1');
    maria.CallProc();
    if (maria.isError) {
        maria.ShowErrMsg();
        return;
    }
    ItsGrid.SetStore('grid1', maria.store.YnToBool('SAVEYN'));
    ItsGrid.Get('grid1').autoSizeColumns();
    ItsMsg.Toast(ItsMsg.CommonMsg.SearchComplete(maria.store.Length()));
};

/* 협력사 선택 → 클레임 머리글·품목 조회 (등록 전이면 기본값) */
ItsGrid.Event('grid1').onSelect = function (rowIndex, field) {
    var SMONTH = ItsGrid.GetValue('grid1', rowIndex, 'CLAIMMONTH');
    var CUSTCD = ItsGrid.GetValue('grid1', rowIndex, 'CUSTCD');

    var maria = new ItsMaria('TQM3001_R01', 'INFO_HEAD');
    maria.AddParam('SMONTH', SMONTH);
    maria.AddParam('CUSTCD', CUSTCD);
    maria.CallProc();
    if (maria.isError) {
        maria.ShowErrMsg();
        return;
    }
    var HEAD = maria.store;
    ItsText.SetValue('txt_CLAIMKEY', HEAD.GetValue(0, 'CLAIMKEY'));
    ItsDate.SetValue('date_PLANDATE', HEAD.GetValue(0, 'PLANDATE'));
    ItsDate.SetValue('date_CONFDATE', HEAD.GetValue(0, 'CONFDATE'));
    // 담당: 등록 전이면 로그인한 사원 (TQM2001_R01 판정자 기본값과 같은 방식)
    ItsFind.SetValue('find_EMPCD', HEAD.GetValue(0, 'CLAIMKEY') == '' ? ItsPage.EMPCD : HEAD.GetValue(0, 'EMPCD'));
    ItsText.SetValue('txt_RECVNM', HEAD.GetValue(0, 'RECVNM'));
    ItsText.SetValue('txt_REFNM', HEAD.GetValue(0, 'REFNM'));
    ItsText.SetValue('txt_TITLE', HEAD.GetValue(0, 'TITLE'));
    ItsText.SetValue('txt_REMARK', HEAD.GetValue(0, 'REMARK'));
    ItsFind.SetValue('find_REVEMP', HEAD.GetValue(0, 'REVEMP'));
    IsApproved = HEAD.GetValue(0, 'APRVYN') == 'Y';
    ItsNum.SetValue('num_RATE_IND', HEAD.GetValue(0, 'RATE_IND'));
    ItsNum.SetValue('num_RATE_SORT', HEAD.GetValue(0, 'RATE_SORT'));
    ItsNum.SetValue('num_VALADD', HEAD.GetValue(0, 'VALADD'));

    maria = new ItsMaria('TQM3001_R01', 'LIST_ITEM');
    maria.AddParam('SMONTH', SMONTH);
    maria.AddParam('CUSTCD', CUSTCD);
    maria.CallProc();
    if (maria.isError) {
        maria.ShowErrMsg();
        return;
    }
    ItsGrid.SetStore('grid2', maria.store);

    maria = new ItsMaria('TQM3001_R01', 'LIST_COST');
    maria.AddParam('SMONTH', SMONTH);
    maria.AddParam('CUSTCD', CUSTCD);
    maria.CallProc();
    if (maria.isError) {
        maria.ShowErrMsg();
        return;
    }
    ItsGrid.SetStore('grid3', maria.store);

    // 등록 전이면 공정품/완성품(3)·공구비(8) 비율 기본값 100%
    if (HEAD.GetValue(0, 'CLAIMKEY') == '') {
        for (var i = 0; i < ItsGrid.Length('grid3'); i++) {
            var seq = Number(ItsGrid.GetValue('grid3', i, 'COSTSEQ'));
            if (seq == 3 || seq == 8) ItsGrid.SetValue('grid3', i, 'RATIO', 100);
        }
    }
    Recalc();
};

/* 화면 계산 — 프로시저 SAVE 와 같은 식 (저장하면 프로시저가 다시 계산해서 저장한다) */
function Recalc() {
    if (IsRecalc) return;
    IsRecalc = true;

    var RATE_IND = Number(ItsNum.GetValue('num_RATE_IND')) || 0;
    var RATE_SORT = Number(ItsNum.GetValue('num_RATE_SORT')) || 0;
    var VALADD = Number(ItsNum.GetValue('num_VALADD')) || 0;

    // 1. 제반비용 산출 8줄
    var ETCTOT = 0;
    for (var c = 0; c < ItsGrid.Length('grid3'); c++) {
        var seq = Number(ItsGrid.GetValue('grid3', c, 'COSTSEQ'));
        var q = Number(ItsGrid.GetValue('grid3', c, 'QTY')) || 0;
        var r = Number(ItsGrid.GetValue('grid3', c, 'RATIO')) || 0;
        var p = Number(ItsGrid.GetValue('grid3', c, 'PRICE')) || 0;
        if (seq == 1 || seq == 2) p = RATE_IND;
        else if (seq == 4) p = VALADD;
        else if (seq == 5) p = RATE_SORT;

        var amt = 0;
        if (seq == 1 || seq == 2 || seq == 5) amt = q * r * p;           // 시간 × 인원 × 임율
        else if (seq == 3 || seq == 8) amt = q * p * r / 100;            // 수량 × 원가 × 비율(%)
        else if (seq == 4 || seq == 7) amt = q * p;                      // 정지시간 × 부가가치액, 건수 × 포상금
        else if (seq == 6) amt = p;                                      // 실비 정산
        amt = Math.round(amt);

        ItsGrid.SetValue('grid3', c, 'PRICE', p);
        ItsGrid.SetValue('grid3', c, 'AMT', amt);
        ETCTOT += amt;
    }

    // 2. 품목: 불량금액 → 제반비용 배분 → 예정금액, 인정·확정금액
    var SUMQTY = 0;
    for (var i = 0; i < ItsGrid.Length('grid2'); i++) {
        SUMQTY += Number(ItsGrid.GetValue('grid2', i, 'CLAIMQTY')) || 0;
    }
    var BADTOT = 0, TOTAMT = 0, ACPTTOT = 0, CONFTOT = 0;
    for (var j = 0; j < ItsGrid.Length('grid2'); j++) {
        var CLAIMQTY = Number(ItsGrid.GetValue('grid2', j, 'CLAIMQTY')) || 0;
        var INPRICE = Number(ItsGrid.GetValue('grid2', j, 'INPRICE')) || 0;
        var MFGPRICE = Number(ItsGrid.GetValue('grid2', j, 'MFGPRICE')) || 0;
        var SALEPRICE = Number(ItsGrid.GetValue('grid2', j, 'SALEPRICE')) || 0;
        var OBJAMT = Number(ItsGrid.GetValue('grid2', j, 'OBJAMT')) || 0;
        var BASEPRICE = Number(ItsGrid.GetValue('grid2', j, 'BASEPRICE')) || 0;
        var SHARERATE = Number(ItsGrid.GetValue('grid2', j, 'SHARERATE')) || 0;
        var ACPTQTY = Number(ItsGrid.GetValue('grid2', j, 'ACPTQTY')) || 0;

        var APPLYPRICE = SALEPRICE > 0 ? SALEPRICE : (MFGPRICE > 0 ? MFGPRICE : INPRICE);
        var BADAMT = Math.round(CLAIMQTY * APPLYPRICE);
        var ETCAMT = SUMQTY > 0 ? Math.round(ETCTOT * CLAIMQTY / SUMQTY) : 0;
        var CLAIMAMT = BADAMT + ETCAMT;
        var ACPTAMT = Math.round((BASEPRICE > 0 ? BASEPRICE : APPLYPRICE) * SHARERATE / 100 * ACPTQTY);
        if (OBJAMT > 0 && ACPTAMT > OBJAMT) ACPTAMT = OBJAMT;   // 신청금액이 있으면 그 한도
        var CONFAMT = CLAIMAMT - ACPTAMT;

        ItsGrid.SetValue('grid2', j, 'APPLYPRICE', APPLYPRICE);
        ItsGrid.SetValue('grid2', j, 'BADAMT', BADAMT);
        ItsGrid.SetValue('grid2', j, 'ETCAMT', ETCAMT);
        ItsGrid.SetValue('grid2', j, 'CLAIMAMT', CLAIMAMT);
        ItsGrid.SetValue('grid2', j, 'ACPTAMT', ACPTAMT);
        ItsGrid.SetValue('grid2', j, 'CONFAMT', CONFAMT);
        BADTOT += BADAMT; TOTAMT += CLAIMAMT; ACPTTOT += ACPTAMT; CONFTOT += CONFAMT;
    }

    ItsNum.SetValue('num_BADTOT', BADTOT);
    ItsNum.SetValue('num_ETCTOT', ETCTOT);
    ItsNum.SetValue('num_TOTAMT', TOTAMT);
    ItsNum.SetValue('num_ACPTTOT', ACPTTOT);
    ItsNum.SetValue('num_CONFTOT', CONFTOT);

    IsRecalc = false;
}

/* 단가·이의제기·제반비용 산출 값을 고치면 다시 계산 */
ItsGrid.Event('grid2').onChanged = function (rowIndex, field) {
    if (['INPRICE', 'MFGPRICE', 'SALEPRICE', 'OBJAMT', 'BASEPRICE', 'SHARERATE', 'ACPTQTY'].indexOf(field) < 0) {
        return;
    }
    Recalc();
};

ItsGrid.Event('grid3').onChanged = function (rowIndex, field) {
    if (['QTY', 'RATIO', 'PRICE'].indexOf(field) < 0) {
        return;
    }
    Recalc();
};

ItsNum.Event('num_RATE_IND').onChanged = function (value, oldvalue) { Recalc(); };
ItsNum.Event('num_RATE_SORT').onChanged = function (value, oldvalue) { Recalc(); };
ItsNum.Event('num_VALADD').onChanged = function (value, oldvalue) { Recalc(); };

/* 저장: 머리글 + 품목(그리드 전체, 화면 순서 = NO) */
ItsButton.EventSave = function () {
    if (ItsGrid.Length('grid1') == 0) {
        ItsMsg.Alert('협력사를 먼저 조회하세요.');
        return;
    }

    ItsGrid.FinishEditing('grid2');

    if (ItsGrid.Length('grid2') == 0) {
        ItsMsg.Alert('저장할 품목이 없습니다.');
        return;
    }

    var CUSTROW = ItsGrid.GetCurrentIndex('grid1');
    var CUSTCD = ItsGrid.GetValue('grid1', CUSTROW, 'CUSTCD');

    // 승인된 클레임: 이의제기·확정 내용(신청금액·기준단가·분담률·인정수량)만 저장
    if (IsApproved) {
        SaveObjection(CUSTROW, CUSTCD);
        return;
    }

    var maria = new ItsMaria('TQM3001_R01', 'SAVE');
    maria.AddParam('SMONTH', ItsGrid.GetValue('grid1', CUSTROW, 'CLAIMMONTH'));
    maria.AddParam('CUSTCD', CUSTCD);
    maria.AddPanel('hdiv1');   // 머리글 + 임율(RATE_IND·RATE_SORT·VALADD) + 검토(REVEMP)

    for (var i = 0; i < ItsGrid.Length('grid2'); i++) {
        var ITEMROW = ItsGrid.GetRowData('grid2', i);
        maria.AddList('ITEMID_LIST', ITEMROW.ITEMID);
        maria.AddList('BADCONT_LIST', ITEMROW.BADCONT);
        maria.AddList('CLAIMQTY_LIST', ITEMROW.CLAIMQTY);
        maria.AddList('INPRICE_LIST', ITEMROW.INPRICE);
        maria.AddList('MFGPRICE_LIST', ITEMROW.MFGPRICE);
        maria.AddList('SALEPRICE_LIST', ITEMROW.SALEPRICE);
        maria.AddList('ITEMREMARK_LIST', ITEMROW.REMARK);
        maria.AddList('OBJAMT_LIST', ITEMROW.OBJAMT);
        maria.AddList('BASEPRICE_LIST', ITEMROW.BASEPRICE);
        maria.AddList('SHARERATE_LIST', ITEMROW.SHARERATE);
        maria.AddList('ACPTQTY_LIST', ITEMROW.ACPTQTY);
    }

    // 제반비용 산출 8줄 (항목 순서)
    ItsGrid.FinishEditing('grid3');
    for (var c = 0; c < ItsGrid.Length('grid3'); c++) {
        var COSTROW = ItsGrid.GetRowData('grid3', c);
        maria.AddList('COSTQTY_LIST', COSTROW.QTY);
        maria.AddList('COSTRATIO_LIST', COSTROW.RATIO);
        maria.AddList('COSTPRICE_LIST', COSTROW.PRICE);
    }

    ItsMsg.Confirm('저장하시겠습니까?', function () {
        maria.CallProc();
        if (maria.isError) {
            maria.ShowErrMsg();
            return;
        }
        ItsMsg.Toast('저장했습니다. 문서번호: ' + maria.store.GetValue(0, 'CLAIMKEY'));
        ItsGrid.Setkey('grid1', 'CUSTCD', CUSTCD);
        ItsButton.EventSearch();
    });
};

/* 이의제기·확정 저장: 신청금액·기준단가·분담률·인정수량만 저장 (승인된 클레임, 승인취소 불필요) */
function SaveObjection(CUSTROW, CUSTCD) {
    var maria = new ItsMaria('TQM3001_R01', 'SAVE_OBJ');
    maria.AddParam('SMONTH', ItsGrid.GetValue('grid1', CUSTROW, 'CLAIMMONTH'));
    maria.AddParam('CUSTCD', CUSTCD);
    for (var i = 0; i < ItsGrid.Length('grid2'); i++) {
        var ITEMROW = ItsGrid.GetRowData('grid2', i);
        if (Number(ITEMROW.CLAIMSEQ) == 0) continue;   // 아직 저장 안 된 새 불량 품목은 제외
        maria.AddList('ITEMID_LIST', ITEMROW.ITEMID);
        maria.AddList('OBJAMT_LIST', ITEMROW.OBJAMT);
        maria.AddList('BASEPRICE_LIST', ITEMROW.BASEPRICE);
        maria.AddList('SHARERATE_LIST', ITEMROW.SHARERATE);
        maria.AddList('ACPTQTY_LIST', ITEMROW.ACPTQTY);
    }

    ItsMsg.Confirm('승인된 클레임입니다. 이의제기·확정 내용(신청금액·기준단가·분담률·인정수량)만 저장하시겠습니까?', function () {
        maria.CallProc();
        if (maria.isError) {
            maria.ShowErrMsg();
            return;
        }
        ItsMsg.Toast('이의제기·확정 내용을 저장했습니다.');
        ItsGrid.Setkey('grid1', 'CUSTCD', CUSTCD);
        ItsButton.EventSearch();
    });
}

/* 삭제: 선택한 협력사의 클레임 삭제 */
ItsButton.EventDelete = function () {
    if (ItsGrid.Length('grid1') == 0) {
        ItsMsg.Alert('협력사를 먼저 조회하세요.');
        return;
    }

    var CUSTROW = ItsGrid.GetCurrentIndex('grid1');
    if (ItsGrid.GetValue('grid1', CUSTROW, 'CLAIMKEY') == '') {
        ItsMsg.Alert('등록한 클레임이 없습니다.');
        return;
    }

    var CUSTCD = ItsGrid.GetValue('grid1', CUSTROW, 'CUSTCD');
    var maria = new ItsMaria('TQM3001_R01', 'DELETE');
    maria.AddParam('SMONTH', ItsGrid.GetValue('grid1', CUSTROW, 'CLAIMMONTH'));
    maria.AddParam('CUSTCD', CUSTCD);

    ItsMsg.Confirm('[' + ItsGrid.GetValue('grid1', CUSTROW, 'CUSTNM') + '] 저장된 클레임(' + ItsGrid.GetValue('grid1', CUSTROW, 'CLAIMKEY') + ')을 품목까지 모두 삭제하시겠습니까?', function () {
        maria.CallProc();
        if (maria.isError) {
            maria.ShowErrMsg();
            return;
        }
        ItsMsg.Toast(ItsMsg.CommonMsg.DeleteComplete(1));
        ItsGrid.Setkey('grid1', 'CUSTCD', CUSTCD);
        ItsButton.EventSearch();
    });
};

/* [클레임통보서 출력] 체크한 협력사들의 저장된 클레임 → 클레임마다 공문서 + 산출내역서 (리포트 TQM3001.exe R01)
   체크한 줄이 없으면 선택한 한 줄. CUSTCD = 귀책처코드 쉼표 구분 */
ItsButton.Event('btn_PRINT_CLAIM').onClick = function () {
    if (ItsGrid.Length('grid1') == 0) {
        ItsMsg.Alert('협력사를 먼저 조회하세요.');
        return;
    }

    var rows = [];
    for (var i = 0; i < ItsGrid.Length('grid1'); i++) {
        if (ItsGrid.IsChecked('grid1', i)) rows.push(i);
    }
    if (rows.length == 0) rows.push(ItsGrid.GetCurrentIndex('grid1'));

    var custCds = [], notSaved = [];
    for (var k = 0; k < rows.length; k++) {
        if (ItsGrid.GetValue('grid1', rows[k], 'CLAIMKEY') == '')
            notSaved.push(ItsGrid.GetValue('grid1', rows[k], 'CUSTNM'));
        else
            custCds.push(ItsGrid.GetValue('grid1', rows[k], 'CUSTCD'));
    }
    if (notSaved.length > 0) {
        ItsMsg.Alert('저장한 클레임만 출력할 수 있습니다. 먼저 저장하세요.\n- ' + notSaved.join(', '));
        return;
    }

    var rpt = new ItsXtraRpt('TQM3001_R01');
    rpt.AddParam('SMONTH', ItsGrid.GetValue('grid1', rows[0], 'CLAIMMONTH'));   // 목록은 한 발생월
    rpt.AddParam('CUSTCD', custCds.join(','));
    rpt.CallPop();
    if (rpt.isError) {
        ItsMsg.Alert(rpt.errMessage);
    }
};

/* 오른쪽(머리글·품목) 비우기 */
function ClearClaim() {
    ItsText.SetValue('txt_CLAIMKEY', '');
    ItsDate.SetValue('date_PLANDATE', '');
    ItsDate.SetValue('date_CONFDATE', '');
    ItsFind.SetValue('find_EMPCD', '');
    ItsText.SetValue('txt_RECVNM', '');
    ItsText.SetValue('txt_REFNM', '');
    ItsText.SetValue('txt_TITLE', '');
    ItsText.SetValue('txt_REMARK', '');
    ItsFind.SetValue('find_REVEMP', '');
    ItsNum.SetValue('num_RATE_IND', 0);
    ItsNum.SetValue('num_RATE_SORT', 0);
    ItsNum.SetValue('num_VALADD', 0);
    ItsNum.SetValue('num_BADTOT', 0);
    ItsNum.SetValue('num_ETCTOT', 0);
    ItsNum.SetValue('num_TOTAMT', 0);
    ItsNum.SetValue('num_ACPTTOT', 0);
    ItsNum.SetValue('num_CONFTOT', 0);
    ItsGrid.Clear('grid2');
    ItsGrid.Clear('grid3');
}
