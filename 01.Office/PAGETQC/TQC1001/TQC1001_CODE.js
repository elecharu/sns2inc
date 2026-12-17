/// <reference path="../../Script/reference.js" />

// 검사기준 목록 관리 팝업 (2026-12-17 신정수) — 자주검사 기준관리(TQC1001_R02)·출하검사 기준관리(TQC1001_R03) 공용
//   검사항목 그리드의 검사방법·측정기기·측정부위·검사주기·단위 목록(공통코드)을 공통코드 화면에 가지 않고 이 화면에서 추가·수정·삭제
//   - 그리드 칸의 목록을 펼치면 맨 아래 "목록 관리…" → 고르면 그 목록 팝업이 열림 (칸 값은 그대로)
//   - 이름만 적으면 코드는 저장할 때 자동으로 붙음 (프로시저 TQC1001_CODE)
//   - 검사기준에서 쓰는 값은 삭제 불가 → 사용 체크를 풀면 목록에서만 숨김 (예전 기준에는 이름이 그대로 보임)
//   - 검사방법·검사주기는 코드가 판정 방식·검사 횟수 계산에 쓰여서 이름·순서만 바꿈 (행추가·삭제·사용 해제 막음)
//   - 팝업에서 저장·삭제하면 이 화면 그리드의 목록을 바로 다시 읽음 (다른 탭에 열린 화면·현장·태블릿은 다시 열 때 반영)
var CODE_MNG_VALUE = '__CODE_MNG__';
var CODE_MNG_LABEL = '▶ 목록 관리…';
var CODE_GROUPS = { STDCHKTP: '검사방법', STDMACHINE: '측정기기', STDPOINT: '측정부위', STDCYCLE: '검사주기', STDUNIT: '단위' };
var codeMng = { editGrid: '', grids: [], gpcd: '', lock: 'N', changed: false };

// 화면 ItsPage.Load 끝에서 부름. editGrid = 목록 관리 항목을 넣을 편집 그리드, otherGrids = 목록만 새로 고칠 그리드(복사·추가 팝업 등)
function CODE_MNG_INIT(editGrid, otherGrids) {
    codeMng.editGrid = editGrid;
    codeMng.grids = [editGrid].concat(otherGrids || []);

    // 팝업 그리드
    ItsGrid.Create('grid_CODE', { isCheckBoxGrid: true }, [
        column.create('코드', 'TPCD', { width: 60, hidden: true }),
        column.create('LOCKYN', 'LOCKYN', { width: 50, hidden: true }),
        column.create('순서', 'SORTNO', { width: 60, columnType: enumColumnTypes.number, decimalPrecision: 0, readOnly: false }),
        column.create('이름', 'TPNM', { width: 220, readOnly: false }),
        column.create('사용', 'USEYN', { width: 60, columnType: enumColumnTypes.check, readOnly: false }),
        column.create('쓰는 곳(건)', 'USECNT', { width: 90, columnType: enumColumnTypes.number, decimalPrecision: 0 }),
        column.split()
    ]);

    // 잠긴 목록(검사방법·검사주기)은 사용 체크를 못 바꿈
    ItsGrid.Get('grid_CODE').beginningEdit.addHandler(function (s, e) {
        var col = s.columns[e.col];
        if (col && col.binding == 'USEYN' && e.panel == s.cells && codeMng.lock == 'Y') e.cancel = true;
    });

    // 편집 그리드에서 "목록 관리…" 를 고르면 칸 값은 그대로 두고 팝업을 연다
    ItsGrid.Get(editGrid).cellEditEnding.addHandler(function (s, e) {
        var col = s.columns[e.col];
        if (!col || !CODE_GROUPS[col.binding] || e.panel != s.cells || !s.activeEditor) return;
        if (s.activeEditor.value != CODE_MNG_LABEL) return;
        e.cancel = true;
        var gpcd = col.binding;
        setTimeout(function () { CODE_MNG_OPEN(gpcd); }, 0);
    });

    CODE_MNG_LOAD_ALL();
}

// 다섯 목록을 한 번에 읽어 그리드 콤보 목록(DataMap)을 바꿔 끼움
function CODE_MNG_LOAD_ALL() {
    var maria = new ItsMaria('TQC1001_CODE', 'LIST_ALL');
    maria.CallProc();
    if (maria.isError) {
        maria.ShowErrMsg();
        return;
    }

    var all = {};    // 목록별 전체 (사용 해제 포함, 그리드에 예전 값 이름을 보여주려고)
    var use = {};    // 목록별 사용 중 (드롭다운·엑셀·단위 해석용)
    for (var g in CODE_GROUPS) { all[g] = []; use[g] = []; }
    maria.store.data.forEach(function (d) {
        if (!all[d.GPCD]) return;
        all[d.GPCD].push({ Label: d.Label, Value: d.Value });
        if (d.USEYN == 'Y') use[d.GPCD].push({ Label: d.Label, Value: d.Value });
    });

    codeMng.grids.forEach(function (id) {
        var grid = ItsGrid.Get(id);
        if (!grid) return;
        for (var g in CODE_GROUPS) {
            var idx = -1;
            try { idx = ItsGrid.$colIndex(id, g); } catch (e) { idx = -1; }
            if (idx < 0 || !grid.columns[idx]) continue;

            var isEdit = (id == codeMng.editGrid);
            var items = all[g].slice();
            if (isEdit) items.push({ Label: CODE_MNG_LABEL, Value: CODE_MNG_VALUE });
            var shown = use[g].map(function (d) { return d.Label; });
            if (isEdit) shown.push(CODE_MNG_LABEL);

            var map = new wijmo.grid.DataMap(items, 'Value', 'Label');
            map.getDisplayValues = function (list) { return function () { return list.slice(); }; }(shown);   // 드롭다운에는 사용 중 + 목록 관리
            map._originData = use[g];   // ItsGrid·엑셀 올리기·단위 해석이 쓰는 목록 (Label, Value)
            grid.columns[idx].dataMap = map;
        }
        grid.invalidate();
    });
}

// 팝업 열기
function CODE_MNG_OPEN(gpcd) {
    codeMng.gpcd = gpcd;
    codeMng.lock = (gpcd == 'STDCHKTP' || gpcd == 'STDCYCLE') ? 'Y' : 'N';
    codeMng.changed = false;

    ItsText.SetValue('txt_CODE_GROUP', CODE_GROUPS[gpcd]);
    if (codeMng.lock == 'Y') {
        $('#btn_CODE_ADD, #btn_CODE_DEL').hide();
        $('#lbl_CODE_HINT').text('판정 방식·검사 횟수 계산에 쓰는 목록이라 이름·순서만 바꿀 수 있습니다.');
    } else {
        $('#btn_CODE_ADD, #btn_CODE_DEL').show();
        $('#lbl_CODE_HINT').text('이름만 적으면 코드는 자동으로 붙습니다. 쓰는 곳이 있으면 삭제 대신 사용 체크를 푸세요.');
    }

    if (!CODE_MNG_LOAD()) return;
    ItsPop.Open('pop_CODE');
}

// 팝업 목록 조회
function CODE_MNG_LOAD() {
    var maria = new ItsMaria('TQC1001_CODE', 'LIST_CODE');
    maria.AddParam('GPCD', codeMng.gpcd);
    maria.CallProc();
    if (maria.isError) {
        maria.ShowErrMsg();
        return false;
    }
    ItsGrid.SetStore('grid_CODE', maria.store.YnToBool('USEYN'));
    return true;
}

// [행추가] : 맨 아래 빈 줄 (순서 = 마지막 + 1, 사용 체크)
ItsButton.Event('btn_CODE_ADD').onClick = function () {
    var indx = ItsGrid.Length('grid_CODE');
    var sortNo = 0;
    for (var i = 0; i < indx; i++) sortNo = Math.max(sortNo, Number(ItsGrid.GetValue('grid_CODE', i, 'SORTNO')) || 0);

    ItsGrid.AddRow('grid_CODE', indx, { isRowCheck: true, TPCD: '', LOCKYN: codeMng.lock, SORTNO: sortNo + 1, TPNM: '', USEYN: 'Y', USECNT: 0 });
    ItsGrid.SelectRow('grid_CODE', indx);
};

// [저장] : 체크한 줄 (새 줄은 추가, 있던 줄은 이름·순서·사용 수정)
ItsButton.Event('btn_CODE_SAVE').onClick = function () {
    var rows = [];
    for (var i = 0; i < ItsGrid.Length('grid_CODE'); i++) {
        if (!ItsGrid.IsChecked('grid_CODE', i)) continue;
        if ($.trim(ItsGrid.GetValue('grid_CODE', i, 'TPNM') || '') == '') {
            ItsGrid.SelectRow('grid_CODE', i);
            ItsMsg.Alert((i + 1) + '행 이름을 입력하세요.');
            return;
        }
        rows.push(i);
    }
    if (rows.length == 0) {
        ItsMsg.Alert('저장할 줄이 없습니다. 고친 줄은 자동으로 체크됩니다.');
        return;
    }

    ItsMsg.Confirm('저장하시겠습니까?', function () {
        var maria = new ItsMaria('TQC1001_CODE', 'SAVE_CODE');
        maria.AddParam('GPCD', codeMng.gpcd);
        rows.forEach(function (i) {
            var use = ItsGrid.GetValue('grid_CODE', i, 'USEYN');
            maria.AddList('TPCD_LIST', ItsGrid.GetValue('grid_CODE', i, 'TPCD') || '');
            maria.AddList('TPNM_LIST', $.trim(ItsGrid.GetValue('grid_CODE', i, 'TPNM') || ''));
            maria.AddList('SORTNO_LIST', ItsGrid.GetValue('grid_CODE', i, 'SORTNO'));
            maria.AddList('USEYN_LIST', (use === true || use == 'true' || use == 'Y') ? 'Y' : 'N');
        });
        maria.CallProc();
        if (maria.isError) {
            maria.ShowErrMsg();
            return;
        }

        CODE_MNG_LOAD();
        CODE_MNG_LOAD_ALL();   // 화면 그리드 목록에 바로 반영
        ItsMsg.Toast('저장되었습니다.');
    });
};

// [삭제] : 체크한 줄. 새 줄(저장 전)은 그냥 지우고, 저장된 값은 쓰는 곳이 없을 때만 삭제
ItsButton.Event('btn_CODE_DEL').onClick = function () {
    var newRows = [], codes = [], names = [];
    for (var i = 0; i < ItsGrid.Length('grid_CODE'); i++) {
        if (!ItsGrid.IsChecked('grid_CODE', i)) continue;
        var tpcd = ItsGrid.GetValue('grid_CODE', i, 'TPCD') || '';
        if (tpcd == '') { newRows.push(i); continue; }
        if ((Number(ItsGrid.GetValue('grid_CODE', i, 'USECNT')) || 0) > 0) {
            ItsGrid.SelectRow('grid_CODE', i);
            ItsMsg.Alert('[' + ItsGrid.GetValue('grid_CODE', i, 'TPNM') + '] 은(는) 검사기준 ' + ItsGrid.GetValue('grid_CODE', i, 'USECNT')
                + '건에서 쓰고 있어 삭제할 수 없습니다.\n사용 체크를 풀고 저장하면 목록에서만 숨겨집니다.');
            return;
        }
        codes.push(tpcd);
        names.push(ItsGrid.GetValue('grid_CODE', i, 'TPNM'));
    }
    if (newRows.length == 0 && codes.length == 0) {
        ItsMsg.Alert('삭제할 줄을 체크하세요.');
        return;
    }

    // 저장 전 새 줄만이면 그냥 지움
    if (codes.length == 0) {
        for (var j = newRows.length - 1; j >= 0; j--) ItsGrid.RemoveRow('grid_CODE', newRows[j]);
        return;
    }

    ItsMsg.Confirm('삭제하시겠습니까?\n\n' + names.join(', '), function () {
        var maria = new ItsMaria('TQC1001_CODE', 'DEL_CODE');
        maria.AddParam('GPCD', codeMng.gpcd);
        codes.forEach(function (c) { maria.AddList('TPCD_LIST', c); });
        maria.CallProc();
        if (maria.isError) {
            maria.ShowErrMsg();
            return;
        }

        CODE_MNG_LOAD();
        CODE_MNG_LOAD_ALL();
        ItsMsg.Toast('삭제되었습니다.');
    });
};
