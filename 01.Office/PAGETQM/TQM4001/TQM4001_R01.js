/// <reference path="../../Script/reference.js" />

/* 페이지 로드 시 수행 */
ItsPage.Load = function () {

    // 검사구분
    ItsGrid.Create('grid1', { isCheckBoxGrid: false }, [
        column.create('검사구분코드', 'STDTP', { width: 90, align: 'center', hidden: true }),
        column.create('검사구분', 'STDTPNM', { width: 110, align: 'center' }),
        column.split()
    ]);

    // 사용중 검사기준이 있는 품목
    // 2026-12-08 앞 체크박스 뺌: SPC관리 칸을 직접 체크/해제하고 [SPC관리항목 저장]
    ItsGrid.Create('grid2', { isCheckBoxGrid: false }, [
        column.create('SPC관리', 'SPC_YN', { width: 80, columnType: enumColumnTypes.check, readOnly: false }),
        column.create('SPC관리(조회값)', 'SPC_YN_ORG', { width: 80, hidden: true }),
        column.create('품목유형', 'ITEMCG', { width: 80, columnType: enumColumnTypes.combo, gpcd: 'DM100', align: 'center' }),
        column.create('품목ID', 'ITEMID', { hidden: true, width: 150, align: 'center' }),
        column.create('품목코드', 'ITEMCD', { width: 150 }),
        column.create('품명', 'ITEMNM', { width: 250 }),
        column.split()
    ]);

    // 측정 검사항목별 CPK, PPK
    // 2026-12-08 앞 체크박스 뺌: SPC관리 칸 체크한 줄은 저장, 조회 때 Y 였다가 해제한 줄은 삭제
    ItsGrid.Create('grid3', { isCheckBoxGrid: false }, [
        column.create('SPC관리', 'SPC_YN', { width: 80, columnType: enumColumnTypes.check, readOnly: false }),
        column.create('SPC관리(조회값)', 'SPC_YN_ORG', { width: 80, hidden: true }),
        column.create('검사항목코드', 'STDCD', { width: 90 }),
        column.create('검사항목', 'STDNM', { width: 150 }),
        column.create('세부항목', 'STDPART', { width: 100 }),
        column.create('세부공정', 'PRCDETAIL', { width: 100, columnType: enumColumnTypes.combo, gpcd: 'PRCDETAIL', align: 'center' }),
        column.create('특성', 'FEATURE', { width: 100, align: 'center' }),
        column.create('검사규격', 'STDJUDGE', { width: 160 }),   // TQC1001_R02 에서 입력한 판정기준
        column.create('CPK', 'CPK', { width: 80, columnType: enumColumnTypes.number, decimalPrecision: 3, readOnly: false }),
        column.create('PPK', 'PPK', { width: 80, columnType: enumColumnTypes.number, decimalPrecision: 3, readOnly: false }),
        column.create('X-Bar UCL', 'XBAR_UCL', { width: 80, columnType: enumColumnTypes.number, decimalPrecision: 3, readOnly: false }),
        column.create('X-Bar LCL', 'XBAR_LCL', { width: 80, columnType: enumColumnTypes.number, decimalPrecision: 3, readOnly: false }),
        column.create('X-Bar USL', 'XBAR_USL', { width: 80, columnType: enumColumnTypes.number, decimalPrecision: 3, readOnly: false }),
        column.create('X-Bar LSL', 'XBAR_LSL', { width: 80, columnType: enumColumnTypes.number, decimalPrecision: 3, readOnly: false }),
        column.create('R UCL', 'R_UCL', { width: 80, columnType: enumColumnTypes.number, decimalPrecision: 3, readOnly: false }),
        column.create('R USL', 'R_USL', { width: 80, columnType: enumColumnTypes.number, decimalPrecision: 3, readOnly: false }),
        column.split()
    ]);

    ItsCombo.SetValue('cmb_FACTORYCD', '07');   // 공장 기본값 (onChanged 로 품목 find 법인·공장도 들어감)
};

/* 공장이 정해지면 품목 find 에 법인(REF01)·공장(REF03) 넣기. 법인코드는 공장 콤보 목록 줄의 REF01(DC_COMBO FACTORYCD) */
ItsCombo.Event('cmb_FACTORYCD').onChanged = function (value) {
    var companycd = $('#cmb_FACTORYCD').siblings('ul').children('li').filter('[data-value="' + value + '"]').attr('data-ref01');
    if (companycd == undefined || companycd == 'undefined') companycd = '';
    ItsFind.SetRef01('sdiv1_find_ITEMID', companycd);
    ItsFind.SetRef03('sdiv1_find_ITEMID', value);
};
/******************************************************************************************************************************************************************************/
/* 조회 */
ItsButton.EventSearch = function () {
    ItsGrid.Clear('grid2');
    ItsGrid.Clear('grid3');

    var maria = new ItsMaria('TQM4001_R01', 'LIST_STDTP');

    maria.CallProc();

    if (maria.isError) {
        maria.ShowErrMsg();
        return;
    }

    ItsGrid.SetStore('grid1', maria.store);

    ItsMsg.Toast(ItsMsg.CommonMsg.SearchComplete(maria.store.Length()));
};

// 검사구분 선택 - 품목 조회
ItsGrid.Event('grid1').onSelect = function (rowIndex, field) {
    ItsGrid.Clear('grid3');

    var maria = new ItsMaria('TQM4001_R01', 'LIST_ITEM');

    maria.AddParam('STDTP', ItsGrid.GetValue('grid1', ItsGrid.GetCurrentIndex('grid1'), 'STDTP'));
    maria.AddPanel('sdiv1');

    maria.CallProc();

    if (maria.isError) {
        maria.ShowErrMsg();
        return;
    }

    ItsGrid.SetStore('grid2', maria.store.YnToBool('SPC_YN'));
};

// 품목 선택 - 측정 검사항목별 CPK, PPK 조회
ItsGrid.Event('grid2').onSelect = function (rowIndex, field) {
    ItsGrid.Clear('grid3');

    var maria = new ItsMaria('TQM4001_R01', 'LIST_CPKPPK');

    maria.AddParam('STDTP', ItsGrid.GetValue('grid1', ItsGrid.GetCurrentIndex('grid1'), 'STDTP'));
    maria.AddParam('ITEMID', ItsGrid.GetValue('grid2', ItsGrid.GetCurrentIndex('grid2'), 'ITEMID'));

    maria.CallProc();

    if (maria.isError) {
        maria.ShowErrMsg();
        return;
    }

    ItsGrid.SetStore('grid3', maria.store.YnToBool('SPC_YN'));
};
/******************************************************************************************************************************************************************************/
// 체크 칸 값이 Y 인가 (YnToBool 뒤엔 true/false, 숨김 조회값 칸은 'Y'/'N')
function IS_YES(value) {
    var v = (value == null) ? '' : value.toString().toUpperCase();
    return v == 'Y' || v == 'TRUE';
}

// SPC 관리항목 저장 (2026-12-08 등록/삭제 버튼 합침)
// SPC관리 칸을 조회 때와 다르게 바꾼 줄만 처리: 체크 → 등록(ADD_SPC), 해제 → 삭제(DEL_SPC, 그 품목 CPK/PPK 도 같이 삭제)
ItsButton.Event('btn_SAVE_SPC').onClick = function () {
    var STDTP = ItsGrid.GetValue('grid1', ItsGrid.GetCurrentIndex('grid1'), 'STDTP');

    var addList = [];
    var delList = [];
    for (var i = 0; i < ItsGrid.Length('grid2'); i++) {
        var nowYn = IS_YES(ItsGrid.GetValue('grid2', i, 'SPC_YN'));
        var orgYn = IS_YES(ItsGrid.GetValue('grid2', i, 'SPC_YN_ORG'));

        if (nowYn && !orgYn) addList.push(ItsGrid.GetValue('grid2', i, 'ITEMID'));
        if (!nowYn && orgYn) delList.push(ItsGrid.GetValue('grid2', i, 'ITEMID'));
    }

    if (addList.length == 0 && delList.length == 0) {
        ItsMsg.Alert('바뀐 품목이 없습니다.\nSPC관리 칸을 체크하거나 해제한 뒤 저장하세요.');
        return;
    }

    var save = function () {
        if (addList.length > 0) {
            var maria = new ItsMaria('TQM4001_R01', 'ADD_SPC');
            maria.AddParam('STDTP', STDTP);
            for (var a = 0; a < addList.length; a++) maria.AddList('ITEMID_LIST', addList[a]);
            maria.CallProc();
            if (maria.isError) {
                maria.ShowErrMsg();
                return;
            }
        }

        if (delList.length > 0) {
            var maria2 = new ItsMaria('TQM4001_R01', 'DEL_SPC');
            maria2.AddParam('STDTP', STDTP);
            for (var d = 0; d < delList.length; d++) maria2.AddList('ITEMID_LIST', delList[d]);
            maria2.CallProc();
            if (maria2.isError) {
                maria2.ShowErrMsg();
                return;
            }
        }

        ItsMsg.Toast('정상적으로 처리 되었습니다.');
        ItsGrid.Event('grid1').onSelect(ItsGrid.GetCurrentIndex('grid1'));
    };

    if (delList.length > 0) {
        ItsMsg.Confirm('SPC관리를 해제한 품목 ' + delList.length + '건은 검사항목별 CPK, PPK 값도 같이 삭제됩니다.\n저장하시겠습니까?', save);
    } else {
        save();
    }
};
/******************************************************************************************************************************************************************************/
// CPK, PPK 등 값 칸을 고치면 SPC관리 칸을 자동 체크 (체크를 빼먹어 저장 안 되는 일 막기)
var CPKPPK_FIELDS = ['CPK', 'PPK', 'XBAR_UCL', 'XBAR_LCL', 'XBAR_USL', 'XBAR_LSL', 'R_UCL', 'R_USL'];
ItsGrid.Event('grid3').onChanged = function (rowIndex, field, newValue, oldValue, type) {
    if (CPKPPK_FIELDS.indexOf(field) < 0) return;
    if (newValue == oldValue) return;
    if (!IS_YES(ItsGrid.GetValue('grid3', rowIndex, 'SPC_YN'))) {
        ItsGrid.SetValue('grid3', rowIndex, 'SPC_YN', true);
    }
};

// CPK, PPK 저장 (2026-12-08 삭제 버튼 합침)
// SPC관리 칸 체크한 줄은 저장(SAVE_CPKPPK: 있으면 수정, 없으면 추가), 조회 때 Y 였다가 해제한 줄은 삭제(DELETE_CPKPPK)
ItsButton.Event('btn_SAVE_CPKPPK').onClick = function () {
    var STDTP = ItsGrid.GetValue('grid1', ItsGrid.GetCurrentIndex('grid1'), 'STDTP');
    var ITEMID = ItsGrid.GetValue('grid2', ItsGrid.GetCurrentIndex('grid2'), 'ITEMID');

    var maria = new ItsMaria('TQM4001_R01', 'SAVE_CPKPPK');
    maria.AddParam('STDTP', STDTP);
    maria.AddParam('ITEMID', ITEMID);

    var maria2 = new ItsMaria('TQM4001_R01', 'DELETE_CPKPPK');
    maria2.AddParam('STDTP', STDTP);
    maria2.AddParam('ITEMID', ITEMID);

    var cnt = 0;
    var delCnt = 0;
    for (var i = 0; i < ItsGrid.Length('grid3'); i++) {
        if (!IS_YES(ItsGrid.GetValue('grid3', i, 'SPC_YN'))) {
            if (IS_YES(ItsGrid.GetValue('grid3', i, 'SPC_YN_ORG'))) {
                maria2.AddList('STDCD_LIST', ItsGrid.GetValue('grid3', i, 'STDCD'));
                maria2.AddList('STDPART_LIST', ItsGrid.GetValue('grid3', i, 'STDPART'));
                maria2.AddList('PRCDETAIL_LIST', ItsGrid.GetValue('grid3', i, 'PRCDETAIL'));
                delCnt++;
            }
        } else {
            maria.AddList('STDCD_LIST', ItsGrid.GetValue('grid3', i, 'STDCD'));
            maria.AddList('STDPART_LIST', ItsGrid.GetValue('grid3', i, 'STDPART'));
            maria.AddList('PRCDETAIL_LIST', ItsGrid.GetValue('grid3', i, 'PRCDETAIL'));
            maria.AddList('CPK_LIST', ItsGrid.GetValue('grid3', i, 'CPK'));
            maria.AddList('PPK_LIST', ItsGrid.GetValue('grid3', i, 'PPK'));
            maria.AddList('XBAR_UCL_LIST', ItsGrid.GetValue('grid3', i, 'XBAR_UCL'));
            maria.AddList('XBAR_LCL_LIST', ItsGrid.GetValue('grid3', i, 'XBAR_LCL'));
            maria.AddList('XBAR_USL_LIST', ItsGrid.GetValue('grid3', i, 'XBAR_USL'));
            maria.AddList('XBAR_LSL_LIST', ItsGrid.GetValue('grid3', i, 'XBAR_LSL'));
            maria.AddList('R_UCL_LIST', ItsGrid.GetValue('grid3', i, 'R_UCL'));
            maria.AddList('R_USL_LIST', ItsGrid.GetValue('grid3', i, 'R_USL'));
            cnt++;
        }
    }

    if (cnt == 0 && delCnt == 0) {
        ItsMsg.Alert('저장할 검사항목이 없습니다.\nSPC관리 칸을 체크(또는 해제)한 뒤 저장하세요.');
        return;
    }

    var save = function () {
        if (cnt > 0) {
            maria.CallProc();
            if (maria.isError) {
                maria.ShowErrMsg();
                return;
            }
        }

        if (delCnt > 0) {
            maria2.CallProc();
            if (maria2.isError) {
                maria2.ShowErrMsg();
                return;
            }
        }

        ItsMsg.Toast('정상적으로 처리 되었습니다.');
        ItsGrid.Event('grid2').onSelect(ItsGrid.GetCurrentIndex('grid2'));
    };

    if (delCnt > 0) {
        ItsMsg.Confirm('SPC관리를 해제한 검사항목 ' + delCnt + '건의 CPK, PPK 값이 삭제됩니다.\n저장하시겠습니까?', save);
    } else {
        save();
    }
};
/******************************************************************************************************************************************************************************/
