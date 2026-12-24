/// <reference path="../../Script/reference.js" />

var wlKey = { wl: '', pop1: '' };
var wlSnap = '';
var partTarget = 'wl';
var arrPartAll = [];
var partChecked = {};
var arrRepImg = [];
var repImgUploadKey = '';
var attSelIdx = -1;

/* 페이지 로드 시 수행 */
ItsPage.Load = function () {
    ItsGrid.Create('grid1', { isCheckBoxGrid: true, isSubTotalGrid: true }, [
        column.create('공장', 'FACTORYCD', { width: 100, align: 'center', columnType: enumColumnTypes.combo, gpcd: 'FACTORYCD', readOnly: true, hidden: true }),
        column.create('작업장', 'LINECD', { width: 50, align: 'center', columnType: enumColumnTypes.combo, gpcd: 'LINECD', readOnly: true }),
        column.create('공정', 'EQMTP', { width: 80, align: 'center', columnType: enumColumnTypes.combo, gpcd: 'FM100', readOnly: true, hidden: true }),
        column.create('라인', 'EQMGROUP1', { width: 40, align: 'center', columnType: enumColumnTypes.combo, gpcd: 'FM113', readOnly: true }),
        column.create('설비코드', 'EQMCD', { width: 72, readOnly: true }),
        column.create('설비명', 'EQMNM', { width: '*', readOnly: true }),
        column.create('첨부', 'ATTCNT', { width: 82, align: 'center', readOnly: true }),
        column.create('수리시작일자', 'REPSDAY', { width: 82, align: 'center', readOnly: true, columnType: enumColumnTypes.date }),
        column.create('시작시간', 'REPSTIME', { width: 70, align: 'center', readOnly: true, mask: '00:00', hidden: true }),
        column.create('수리종료일자', 'REPEDAY', { width: 100, align: 'center', readOnly: true, columnType: enumColumnTypes.date, hidden: true }),
        column.create('종료시간', 'REPETIME', { width: 70, align: 'center', readOnly: true, mask: '00:00', hidden: true }),
        column.create('수리시간(분)', 'REPMIN', { width: 78, columnType: enumColumnTypes.number, decimalPrecision: 0, readOnly: true, groupType: enumGrouping.sum })
    ]);

    // 첨부 칸에 사진·파일 개수 배지 표시
    ItsGrid.Get('grid1').formatItem.addHandler(function (s, e) {
        if (e.panel != s.cells || s.columns[e.col].binding != 'ATTCNT') {
            return;
        }
        var row = s.rows[e.row].dataItem;
        var imgCnt = Number(row.IMGCNT) || 0;
        var fileCnt = (Number(row.ATTCNT) || 0) - imgCnt;
        e.cell.innerHTML = (imgCnt > 0 ? '<span class="att-bdg img"><i class="fa fa-picture-o"></i>' + imgCnt + '</span>' : '')
            + (fileCnt > 0 ? '<span class="att-bdg"><i class="fa fa-paperclip"></i>' + fileCnt + '</span>' : '');
    });

    WORKLOG_CREATE_GRIDS('wl');
    WORKLOG_CREATE_GRIDS('pop1');

    ItsGrid.Create('grid_REPSEL', {}, [
        column.create('수리종료', 'REPETIME', { width: 130, align: 'center', readOnly: true }),
        column.create('수리시작', 'REPSTIME', { width: 130, align: 'center', readOnly: true }),
        column.create('수리시간(분)', 'REPMIN', { width: 85, columnType: enumColumnTypes.number, decimalPrecision: 0, readOnly: true }),
        column.create('작업장', 'LINECD', { width: 80, align: 'center', columnType: enumColumnTypes.combo, gpcd: 'LINECD', readOnly: true }),
        column.create('설비명', 'EQMNM', { width: 180, readOnly: true }),
        column.create('구분', 'REPGUBUN', { width: 70, align: 'center', readOnly: true }),
        column.create('작업자', 'EMPNMS', { width: 140, readOnly: true }),
        column.create('고장현상(호출이유)', 'MALFUNCTION', { width: 160, readOnly: true })
    ]);

    // 부품 출고이력 (수리시작일 ~ 수리종료일에 수리 설비로 출고된 부품)
    ItsGrid.Create('grid_PART', { isCheckBoxGrid: true }, [
        column.create('출고일자', 'INOUTDATE', { width: 100, align: 'center', readOnly: true }),
        column.create('품목코드', 'ITEMCD', { width: 150, readOnly: true }),
        column.create('품목명', 'ITEMNM', { width: 220, readOnly: true }),
        column.create('규격', 'ITEMSPEC', { width: 200, readOnly: true }),
        column.create('출고수량', 'INOUTQTY', { width: 85, columnType: enumColumnTypes.number, decimalPrecision: 2, readOnly: true }),
        column.create('단위', 'ITEMUNIT', { width: 60, align: 'center', columnType: enumColumnTypes.combo, gpcd: 'DM150', readOnly: true }),
        column.create('비고', 'REMARK', { width: 160, readOnly: true }),
        column.split()
    ]);

    // 사진·첨부파일 목록
    ItsGrid.Create('grid_ATT', { allowSorting: false }, [
        column.create('구분', 'FILETP', { width: 60, align: 'center', readOnly: true }),
        column.create('파일명', 'FILENAME', { width: '*', readOnly: true }),
        column.create('등록일시', 'RTIME', { width: 120, align: 'center', readOnly: true }),
        column.create('등록자', 'EMPNM', { width: 75, align: 'center', readOnly: true }),
        column.create('보기', 'OPEN_FILE', { width: 46, columnType: enumColumnTypes.button, iconCls: 'fa-search' }),
        column.create('받기', 'DOWN_FILE', { width: 46, columnType: enumColumnTypes.button, iconCls: 'fa-download' }),
        column.create('삭제', 'DELETE_FILE', { width: 46, columnType: enumColumnTypes.button, iconCls: 'fa-trash' })
    ]);
    ItsGrid.Get('grid_ATT').columns[ItsGrid.$colIndex('grid_ATT', 'FILETP')].isContentHtml = true;

    // 팝업 내 그리드 콤보·달력 표시 위치 보정
    var orgShowPopup = wijmo.showPopup;
    wijmo.showPopup = function (popup, ref) {
        var ret = orgShowPopup.apply(this, arguments);
        if (ref instanceof HTMLElement && popup.parentElement != document.body && $(ref).closest('.ui-dialog').length > 0) {
            var rc = ref.getBoundingClientRect();
            var top = rc.bottom;
            if (top + popup.offsetHeight > window.innerHeight && rc.top > popup.offsetHeight) {
                top = rc.top - popup.offsetHeight;
            }
            popup.style.transform = 'none';
            popup.style.left = Math.max(0, Math.min(rc.left, window.innerWidth - popup.offsetWidth)) + 'px';
            popup.style.top = top + 'px';
        }
        return ret;
    };

    $('#pop_PART').on('input', '#pp_txt_KEYWORD', function () {
        PART_FILTER();
    });

    $('#div_REPIMG_LIST').on('click', '.repimg-thumb', function () {
        var index = parseInt($(this).attr('data-index'), 10);
        REPIMG_SELECT(index);
        ItsGrid.SelectRow('grid_ATT', index);
    });

    ItsDateRange.SetInitValueFrom('date_SEARCH', ItsHelper.AddDay(-7, ItsHelper.GetYearMonthDay()));
    REPIMG_LIST('');
};

// 작업장 변경 시 공정·라인 콤보 연동
ItsCombo.Event('cmb_LINECD').onChanged = function () {
    var lineCd = ItsCombo.GetValue('cmb_LINECD');
    ItsCombo.SetRef01('cmb_EQMTP', lineCd);
    ItsCombo.SetValue('cmb_EQMTP', '', false);

    ItsCombo.SetRef01('cmb_EQMGROUP1', lineCd, false);
    ItsCombo.SetRef02('cmb_EQMGROUP1', '');
    ItsCombo.SetValue('cmb_EQMGROUP1', '', false);
};

// 공정 변경 시 라인 콤보 연동
ItsCombo.Event('cmb_EQMTP').onChanged = function () {
    ItsCombo.SetRef02('cmb_EQMGROUP1', ItsCombo.GetValue('cmb_EQMTP'));
    ItsCombo.SetValue('cmb_EQMGROUP1', '', false);
};

// 공무작업일지 목록 조회 (저장 안 한 수정이 있으면 확인)
ItsButton.EventSearch = function () {
    WORKLOG_LEAVE(WORKLOG_SEARCH);
};

// 조회조건·목록 초기화 시 가운데 공무작업일지도 비움
var orgEventInit = ItsButton.EventInit;
ItsButton.EventInit = function () {
    WORKLOG_LEAVE(function () {
        WORKLOG_PANEL_OPEN('');
        orgEventInit();
    });
};

// 목록 조회 및 가운데 공무작업일지 비움
function WORKLOG_SEARCH() {
    WORKLOG_PANEL_OPEN('');

    var maria = new ItsMaria('EQM1001_R01', 'LIST_EQMREP');
    maria.AddPanel('sdiv1');
    maria.CallProc();
    if (maria.isError) {
        maria.ShowErrMsg();
        return;
    }

    ItsGrid.SetStore('grid1', maria.store);
    ItsMsg.Toast(ItsMsg.CommonMsg.SearchComplete(maria.store.Length()));
}

// 공무작업일지 등록 대상 수리 기록 조회 (저장 안 한 수정이 있으면 확인)
ItsButton.EventAdd = function () {
    WORKLOG_LEAVE(WORKLOG_REPSEL_OPEN);
};

// 수리 기록 선택 팝업 열기
function WORKLOG_REPSEL_OPEN() {
    var maria = new ItsMaria('EQM1001_R01', 'LIST_REP_WAIT');
    maria.AddPanel('sdiv1');
    maria.CallProc();
    if (maria.isError) {
        maria.ShowErrMsg();
        return;
    }
    if (maria.store.Length() == 0) {
        ItsMsg.Toast('조회기간(등록일자)에 공무작업일지를 등록할 수리 기록이 없습니다.');
        return;
    }

    ItsGrid.SetStore('grid_REPSEL', maria.store);
    ItsPop.Open('pop_REPSEL');
}

// 가운데 공무작업일지 수정 저장
ItsButton.EventSave = function () {
    var editKey = wlKey.wl;
    if (!editKey) {
        ItsMsg.Toast('왼쪽 목록에서 공무작업일지를 선택하세요.');
        return;
    }
    if (!WORKLOG_SAVE('wl')) {
        return;
    }
    WORKLOG_AFTER_SAVE(editKey);
};

// 체크한 공무작업일지 내용 삭제 (저장 안 한 수정이 있으면 확인)
ItsButton.EventDelete = function () {
    var keys = WORKLOG_CHECKED_KEYS();
    if (keys.length == 0) {
        ItsMsg.Toast('선택된 항목이 없습니다.');
        return;
    }

    WORKLOG_LEAVE(function () {
        ItsMsg.Confirm('선택한 항목을 삭제하시겠습니까?', function () {
            var maria = new ItsMaria('EQM1001_R01', 'DELETE_WORKLOG');
            for (var i = 0; i < keys.length; i++) {
                maria.AddList('EQMREPKEY_LIST', keys[i]);
            }
            maria.CallProc();
            if (maria.isError) {
                maria.ShowErrMsg();
                return;
            }
            ItsMsg.Toast(ItsMsg.CommonMsg.DeleteComplete());
            WORKLOG_SEARCH();
        });
    });
};

// 체크한 공무작업일지 PDF 출력
ItsButton.Event('sdiv1_btn_PRINT').onClick = function () {
    var keys = WORKLOG_CHECKED_KEYS();
    if (keys.length == 0) {
        ItsMsg.Alert('인쇄할 공무작업일지를 체크해주세요.');
        return;
    }

    var rpt = new ItsXtraRpt('EQM1001_R01');
    rpt.AddParam('EQMREPKEY_LIST', keys.join(','));
    rpt.CallPop();
    if (rpt.isError) {
        ItsMsg.Alert(rpt.errMessage);
    }
};

// 목록 행 선택 시 공무작업일지 및 사진·첨부파일 조회 (저장 안 한 수정이 있으면 이동 확인)
ItsGrid.Event('grid1').onSelect = function () {
    var eqmRepKey = ItsGrid.GetValue('grid1', ItsGrid.GetCurrentIndex('grid1'), 'EQMREPKEY');
    if (eqmRepKey == wlKey.wl) {
        return;
    }
    WORKLOG_LEAVE(function () {
        WORKLOG_PANEL_OPEN(eqmRepKey);
    }, WORKLOG_SELECT_EDIT_ROW);
};

// 가운데 공무작업일지를 벗어나기 전 저장 안 한 수정이 있으면 확인
function WORKLOG_LEAVE(yesFn, noFn) {
    if (!WORKLOG_IS_CHANGED()) {
        yesFn();
        return;
    }
    ItsMsg.Confirm('저장하지 않은 공무작업일지 수정 내용이 있습니다.<br/>이동하면 수정 내용이 사라집니다. 이동하시겠습니까?', yesFn, noFn);
}

// 목록에서 가운데 공무작업일지 행 다시 선택
function WORKLOG_SELECT_EDIT_ROW() {
    for (var i = 0; i < ItsGrid.Length('grid1'); i++) {
        if (ItsGrid.GetValue('grid1', i, 'EQMREPKEY') == wlKey.wl) {
            ItsGrid.SelectRow('grid1', i);
            return;
        }
    }
}

// 수리 기록 선택 팝업 확인
ItsPop.Event('pop_REPSEL').onAddBtnClick = function () {
    var eqmRepKey = ItsGrid.GetValue('grid_REPSEL', ItsGrid.GetCurrentIndex('grid_REPSEL'), 'EQMREPKEY');
    if (!eqmRepKey) {
        ItsMsg.Toast('수리 기록을 선택해주세요.');
        return;
    }

    ItsPop.Close('pop_REPSEL');
    if (!WORKLOG_LOAD('pop1', eqmRepKey)) {
        return;
    }
    ItsPop.Open('pop1');
};

// 수리 기록 선택 팝업 화면 높이 맞춤
ItsPop.Event('pop_REPSEL').onPopOpened = function () {
    POP_FIT('pop_REPSEL');
    $('#grid_REPSEL').height(Math.max(100, $('#pop_REPSEL').height() - 85));
    ItsGrid.Get('grid_REPSEL').refresh(true);
};

// 수리 기록 선택 팝업 닫기
ItsPop.Event('pop_REPSEL').onCancelBtnClick = function () {
    ItsPop.Close('pop_REPSEL');
};

// 공무작업일지 등록 팝업 저장
ItsPop.Event('pop1').onAddBtnClick = function () {
    var editKey = wlKey.pop1;
    if (!WORKLOG_SAVE('pop1')) {
        return;
    }
    WORKLOG_INIT('pop1');
    ItsPop.Close('pop1');
    WORKLOG_AFTER_SAVE(editKey);
};

// 공무작업일지 등록 팝업 닫기
ItsPop.Event('pop1').onCancelBtnClick = function () {
    WORKLOG_INIT('pop1');
    ItsPop.Close('pop1');
};

// 공무작업일지 등록 팝업 화면 높이 맞춤
ItsPop.Event('pop1').onPopOpened = function () {
    POP_FIT('pop1');
};

// 부품 선택 팝업 높이 맞춤
ItsPop.Event('pop_PART').onPopOpened = function () {
    POP_FIT('pop_PART');
    var height = $('#pop_PART').height() - $('#pp_div1').outerHeight(true) - 56;
    if (height > 100) {
        $('#grid_PART').height(height);
        ItsGrid.Get('grid_PART').refresh(true);
    }
};

// 부품 선택 팝업에서 체크한 부품 추가
ItsPop.Event('pop_PART').onAddBtnClick = function () {
    PART_KEEP_CHECKED();
    var gridPart = partTarget + '_grid_PART';
    ItsGrid.Get(gridPart).finishEditing();

    // 출고 부품 추가: 수량 = 출고수량 (출고 행은 비고만 수정)
    var addCnt = 0;
    for (var i = 0; i < arrPartAll.length; i++) {
        var r = arrPartAll[i];
        if (partChecked[r.INOUTKEY] != true) {
            continue;
        }
        ItsGrid.AddRow(gridPart, ItsGrid.Length(gridPart), {
            isRowCheck: false,
            PARTTP: 'OUT',
            INOUTKEY: r.INOUTKEY,
            ITEMID: r.ITEMID,
            INOUTDATE: r.INOUTDATE,
            PARTNM: r.ITEMNM,
            PARTSPEC: r.ITEMSPEC,
            PARTQTY: r.INOUTQTY,
            PARTUNIT: r.ITEMUNIT,
            REMARK: ''
        });
        addCnt++;
    }

    if (addCnt == 0) {
        ItsMsg.Toast('추가할 부품을 선택해주세요.');
        return;
    }
    ItsPop.Close('pop_PART');
};

// 부품 선택 팝업 닫기
ItsPop.Event('pop_PART').onCancelBtnClick = function () {
    ItsPop.Close('pop_PART');
};

// 팝업을 화면 제목 아래(어두운 배경 영역) 가운데에 배치, 넘치면 높이를 줄이고 내용은 팝업 안에서 스크롤
function POP_FIT(id) {
    var $pop = $('#' + id);
    var $dlg = $pop.parent();
    var top = parseInt($('.ui-widget-overlay').css('top'), 10) || 147;
    var maxH = window.innerHeight - top - 8;
    var over = $dlg.outerHeight() - maxH;
    if (over > 0) {
        $pop.height(Math.max(200, $pop.height() - over));
    }
    $dlg.css({ marginTop: 0, top: $(window).scrollTop() + top + Math.max(0, Math.floor((maxH - $dlg.outerHeight()) / 2)) });
}

// 공무작업일지 작업자·사용 부품 그리드 생성
function WORKLOG_CREATE_GRIDS(p) {
    ItsGrid.Create(p + '_grid_EMP', { isCheckBoxGrid: true }, [
        column.create('사번', 'EMPCD', { width: 80, columnType: enumColumnTypes.find, gpcd: 'EMPCD', readOnly: true }),
        column.create('사원명', 'EMPNM', { width: 150 })
    ]);

    ItsGrid.Create(p + '_grid_PART', { isCheckBoxGrid: true }, [
        column.create('부품명', 'PARTNM', { width: 190, readOnly: false }),
        column.create('규격', 'PARTSPEC', { width: 140, readOnly: false }),
        column.create('수량', 'PARTQTY', { width: 60, columnType: enumColumnTypes.number, decimalPrecision: 2, readOnly: false }),
        column.create('단위', 'PARTUNIT', { width: 50, align: 'center', columnType: enumColumnTypes.combo, gpcd: 'DM150', readOnly: false }),
        column.create('비고', 'REMARK', { width: '*', readOnly: false })
    ]);

    // 사용 부품 수정 불가 칸 붙여넣기 차단
    ItsGrid.Get(p + '_grid_PART').pastingCell.addHandler(function (grid, e) {
        if (PART_IS_LOCKED(p + '_grid_PART', e.row, grid.columns[e.col].binding)) {
            e.cancel = true;
        }
    });
}

// 사용 부품 수정 불가 칸 여부 (출고 부품은 비고만, 설비부품은 수량·비고만 수정)
function PART_IS_LOCKED(gridPart, rowIndex, field) {
    var partTp = ItsGrid.GetValue(gridPart, rowIndex, 'PARTTP');
    if (partTp == 'OUT') {
        return field != 'REMARK' && field != 'isRowCheck';
    }
    return partTp == 'PART' && (field == 'PARTNM' || field == 'PARTSPEC' || field == 'PARTUNIT');
}

// 공무작업일지 작업자·사용 부품 버튼 및 그리드 이벤트 바인딩
function WORKLOG_BIND_EVENTS(p) {
    var gridEmp = p + '_grid_EMP';
    var gridPart = p + '_grid_PART';
    var partEditChecked = false;

    // 비가동종료 수정 시 정지시간(분) 계산
    ItsDate.Event(p + '_date_NONEDAY').onChanged = function () {
        WORKLOG_SET_STOPMIN(p);
    };

    ItsText.Event(p + '_txt_NONETIME').onChanged = function () {
        WORKLOG_SET_STOPMIN(p);
    };

    // 부품 선택: 수리시작일 ~ 수리종료일에 수리 설비로 출고된 부품 출고이력
    ItsButton.Event(p + '_btn_PART').onClick = function () {
        var maria = new ItsMaria('EQM1001_R01', 'LIST_PART');
        maria.AddParam('EQMREPKEY', wlKey[p]);
        maria.CallProc();
        if (maria.isError) {
            maria.ShowErrMsg();
            return;
        }

        // 이미 추가된 출고 부품은 목록에서 제외
        var added = {};
        for (var i = 0; i < ItsGrid.Length(gridPart); i++) {
            added[ItsGrid.GetValue(gridPart, i, 'INOUTKEY')] = true;
        }
        arrPartAll = maria.store.data.filter(function (r) {
            return !added[r.INOUTKEY];
        });
        if (arrPartAll.length == 0) {
            ItsMsg.Alert('수리기간(수리시작일 ~ 종료일)에 이 설비로 출고된 부품 중 추가할 부품이 없습니다.');
            return;
        }

        partTarget = p;
        partChecked = {};
        ItsGrid.Clear('grid_PART');
        ItsText.SetValue('pp_txt_KEYWORD', '');
        PART_FILTER();
        ItsPop.Open('pop_PART');
    };

    ItsButton.Event(p + '_btn_PARTSP').onClick = function () {
        ItsGrid.AddRow(gridPart, ItsGrid.Length(gridPart), {
            isRowCheck: false,
            PARTTP: 'SPECIAL',
            INOUTKEY: '',
            ITEMID: '',
            INOUTDATE: '',
            PARTNM: '',
            PARTSPEC: '',
            PARTQTY: '',
            PARTUNIT: '',
            REMARK: ''
        });
    };

    ItsButton.Event(p + '_btn_PARTDEL').onClick = function () {
        WORKLOG_DELETE_CHECKED(gridPart);
    };

    ItsButton.Event(p + '_btn_EMPADD').onClick = function () {
        ItsGrid.AddRow(gridEmp, ItsGrid.Length(gridEmp));
    };

    ItsButton.Event(p + '_btn_EMPDEL').onClick = function () {
        WORKLOG_DELETE_CHECKED(gridEmp);
    };

    ItsGrid.Event(gridPart).onBeginningEdit = function (rowIndex, field) {
        partEditChecked = ItsGrid.IsChecked(gridPart, rowIndex);
        if (PART_IS_LOCKED(gridPart, rowIndex, field)) {
            throw '';
        }
    };

    ItsGrid.Event(gridPart).onChanged = function (rowIndex, field, newValue, oldValue, type) {
        if (type == 'cellEditEnded' && field != 'isRowCheck') {
            ItsGrid.SetValue(gridPart, rowIndex, 'isRowCheck', partEditChecked);
        }
    };

    ItsGrid.Event(gridEmp).onDoubleClick = function (rowIndex, field) {
        ItsGrid.Event(gridEmp).onKeydownEnter(rowIndex, field);
    };

    ItsGrid.Event(gridEmp).onKeydownEnter = function (rowIndex, field) {
        if (field != 'EMPCD') {
            return;
        }
        ItsPop.OpenFindCOM({ gpcd: 'EMPCD' }, function (res) {
            for (var i = 0; i < ItsGrid.Length(gridEmp); i++) {
                if (i != rowIndex && ItsGrid.GetValue(gridEmp, i, 'EMPCD') == res.CODE) {
                    ItsMsg.Alert(res.NAME + '는 추가되어 있는 사원입니다.');
                    return;
                }
            }
            ItsGrid.SetValue(gridEmp, rowIndex, 'EMPCD', res.CODE);
            ItsGrid.SetValue(gridEmp, rowIndex, 'EMPNM', res.NAME);
        });
    };
}

WORKLOG_BIND_EVENTS('wl');
WORKLOG_BIND_EVENTS('pop1');

// 공무작업일지 및 사진·첨부파일 로드
function WORKLOG_PANEL_OPEN(eqmRepKey) {
    if (!WORKLOG_LOAD('wl', eqmRepKey)) {
        wlSnap = '';
        $('#spn_WL_KEY').text('');
        $('#spn_WL_NOTE').text('왼쪽 목록에서 공무작업일지를 선택하세요.');
        REPIMG_LIST('');
        return;
    }

    wlSnap = WORKLOG_SNAP('wl');
    $('#spn_WL_KEY').text(eqmRepKey);
    $('#spn_WL_NOTE').text('');
    REPIMG_LIST(eqmRepKey);
}

// 가운데 공무작업일지 저장 안 한 수정 여부 (불러온 때의 내용과 비교)
function WORKLOG_IS_CHANGED() {
    return wlKey.wl != '' && WORKLOG_SNAP('wl') != wlSnap;
}

// 공무작업일지 현재 내용 (입력 영역 값, 작업자 사번, 사용 부품 행 데이터)
function WORKLOG_SNAP(p) {
    var gridEmp = p + '_grid_EMP';
    var gridPart = p + '_grid_PART';
    ItsGrid.Get(gridEmp).finishEditing();
    ItsGrid.Get(gridPart).finishEditing();

    var panel = [
        ItsPage.GetStore(p + '_div1'),
        ItsPage.GetStore(p + '_div2'),
        ItsPage.GetStore(p + '_div3'),
        ItsPage.GetStore(p + '_div4')
    ];

    var emp = [];
    for (var i = 0; i < ItsGrid.Length(gridEmp); i++) {
        emp.push(ItsGrid.GetValue(gridEmp, i, 'EMPCD') || '');
    }

    var part = [];
    for (var j = 0; j < ItsGrid.Length(gridPart); j++) {
        var row = ItsGrid.GetRowData(gridPart, j);
        delete row.isRowCheck;
        part.push(row);
    }

    return JSON.stringify(panel) + JSON.stringify(emp.filter(Boolean)) + JSON.stringify(part);
}

// 공무작업일지 상세·작업자·사용 부품 조회 및 바인딩
function WORKLOG_LOAD(p, eqmRepKey) {
    wlKey[p] = '';
    WORKLOG_INIT(p);
    if (!eqmRepKey) {
        return null;
    }

    var maria = new ItsMaria('EQM1001_R01', 'GET_EQMREP_WORK');
    maria.AddParam('EQMREPKEY', eqmRepKey);
    maria.CallProc();
    if (maria.isError) {
        maria.ShowErrMsg();
        return null;
    }
    if (maria.store.Length() == 0) {
        ItsMsg.Toast('수리 기록이 없습니다. 다시 조회하세요.');
        return null;
    }

    wlKey[p] = eqmRepKey;

    // [0] 수리 기록·작업일지 → 입력 영역에 Field 이름 기준으로 바인딩
    var r = maria.store.data[0];
    ItsPage.SetStore(p + '_div1', r); // 1 기본정보: 설비코드(설비명은 찾기 컨트롤이 표시)·작업구분·고장유형·고장부위·중단구분
    ItsPage.SetStore(p + '_div2', r); // 2 발생 및 조치 시간: 수리시작·종료·수리시간(분), 비가동발생·종료·정지시간(분)
    ItsPage.SetStore(p + '_div3', r); // 3~5 고장현상·원인분석·조치내역
    ItsPage.SetStore(p + '_div4', r); // 7 특이사항 및 재발방지대책

    // [1] 작업자, [2] 사용 자재·부품
    if (maria.storeExtend1.Length() > 0) {
        ItsGrid.SetStore(p + '_grid_EMP', maria.storeExtend1);
    }
    if (maria.storeExtend2.Length() > 0) {
        ItsGrid.SetStore(p + '_grid_PART', maria.storeExtend2);
    }
    return r;
}

// 정지시간(분) = 비가동발생 ~ 비가동종료
function WORKLOG_SET_STOPMIN(p) {
    var sTime = new Date(ItsDate.GetValue(p + '_date_NONSDAY') + 'T' + ItsText.GetValue(p + '_txt_NONSTIME'));
    var eTime = new Date(ItsDate.GetValue(p + '_date_NONEDAY') + 'T' + ItsText.GetValue(p + '_txt_NONETIME'));
    var stopMin = (eTime - sTime) / 60000;
    ItsNum.SetValue(p + '_num_STOPMIN', stopMin > 0 ? stopMin : 0);
}

// 공무작업일지 입력 영역 초기화
function WORKLOG_INIT(p) {
    ItsPage.InitData(p + '_div1');
    ItsPage.InitData(p + '_div2');
    ItsPage.InitData(p + '_div3');
    ItsPage.InitData(p + '_div4');
    ItsGrid.Clear(p + '_grid_EMP');
    ItsGrid.Clear(p + '_grid_PART');
}

// 공무작업일지 저장
function WORKLOG_SAVE(p) {
    var gridEmp = p + '_grid_EMP';
    var gridPart = p + '_grid_PART';
    ItsGrid.Get(gridEmp).finishEditing();
    ItsGrid.Get(gridPart).finishEditing();

    var maria = new ItsMaria('EQM1001_R01', 'ADD_EQMREP_WORK');
    maria.AddParam('EQMREPKEY', wlKey[p]);
    maria.AddParam('ADDYN', p == 'pop1' ? 'Y' : 'N');
    maria.AddPanel(p + '_div1');
    maria.AddPanel(p + '_div2');
    maria.AddPanel(p + '_div3');
    maria.AddPanel(p + '_div4');

    for (var i = 0; i < ItsGrid.Length(gridEmp); i++) {
        var empCd = ItsGrid.GetValue(gridEmp, i, 'EMPCD');
        if (empCd) {
            maria.AddList('EMPCD_LIST', empCd);
        }
    }

    for (var j = 0; j < ItsGrid.Length(gridPart); j++) {
        var qty = ItsGrid.GetValue(gridPart, j, 'PARTQTY');
        maria.AddList('PARTTP_LIST', ItsGrid.GetValue(gridPart, j, 'PARTTP') || '');
        maria.AddList('INOUTKEY_LIST', ItsGrid.GetValue(gridPart, j, 'INOUTKEY') || '');
        maria.AddList('ITEMID_LIST', ItsGrid.GetValue(gridPart, j, 'ITEMID') || '');
        maria.AddList('PARTNM_LIST', ItsGrid.GetValue(gridPart, j, 'PARTNM') || '');
        maria.AddList('PARTSPEC_LIST', ItsGrid.GetValue(gridPart, j, 'PARTSPEC') || '');
        maria.AddList('PARTQTY_LIST', qty == null ? '' : qty);
        maria.AddList('PARTUNIT_LIST', ItsGrid.GetValue(gridPart, j, 'PARTUNIT') || '');
        maria.AddList('PARTREMARK_LIST', ItsGrid.GetValue(gridPart, j, 'REMARK') || '');
        maria.AddList('INOUTDATE_LIST', ItsGrid.GetValue(gridPart, j, 'INOUTDATE') || '');
    }

    maria.CallProc();
    if (maria.isError) {
        maria.ShowErrMsg();
        return false;
    }
    return true;
}

// 공무작업일지 저장 후 목록 재조회 및 포커스 유지
function WORKLOG_AFTER_SAVE(editKey) {
    ItsMsg.Toast(ItsMsg.CommonMsg.SaveComplete());
    ItsGrid.Setkey('grid1', 'EQMREPKEY', editKey);
    WORKLOG_SEARCH();
    if (wlKey.wl != editKey) {
        WORKLOG_PANEL_OPEN(editKey);
    }
}

// 작업자·사용 부품 그리드 체크 행 삭제
function WORKLOG_DELETE_CHECKED(gridId) {
    ItsGrid.Get(gridId).finishEditing();
    var delCnt = 0;
    for (var i = ItsGrid.Length(gridId) - 1; i >= 0; i--) {
        if (ItsGrid.IsChecked(gridId, i)) {
            ItsGrid.RemoveRow(gridId, i);
            delCnt++;
        }
    }
    if (delCnt == 0) {
        ItsMsg.Toast('선택된 항목이 없습니다.');
    }
}

// 목록 그리드 체크 행의 수리키 배열 반환
function WORKLOG_CHECKED_KEYS() {
    var arrKey = [];
    for (var i = 0; i < ItsGrid.Length('grid1'); i++) {
        if (ItsGrid.IsChecked('grid1', i)) {
            arrKey.push(ItsGrid.GetValue('grid1', i, 'EQMREPKEY'));
        }
    }
    return arrKey;
}

// 부품 선택 그리드 현재 체크 상태 보관 (출고키 기준)
function PART_KEEP_CHECKED() {
    for (var i = 0; i < ItsGrid.Length('grid_PART'); i++) {
        var inoutKey = ItsGrid.GetValue('grid_PART', i, 'INOUTKEY');
        if (ItsGrid.IsChecked('grid_PART', i)) {
            partChecked[inoutKey] = true;
        } else {
            delete partChecked[inoutKey];
        }
    }
}

// 부품 선택 목록 검색어 필터링
function PART_FILTER() {
    PART_KEEP_CHECKED();
    var raw = $.trim(ItsText.GetValue('pp_txt_KEYWORD') || '').toUpperCase();
    var arrWord = raw ? raw.split(/\s+/) : [];
    var arrRow = [];

    for (var i = 0; i < arrPartAll.length; i++) {
        var r = arrPartAll[i];
        var text = ((r.ITEMCD || '') + ' ' + (r.ITEMNM || '') + ' ' + (r.ITEMSPEC || '')).toUpperCase();
        var isMatch = true;
        for (var w = 0; w < arrWord.length; w++) {
            if (text.indexOf(arrWord[w]) < 0) {
                isMatch = false;
                break;
            }
        }
        if (isMatch) {
            var row = $.extend({}, r);
            row.isRowCheck = partChecked[r.INOUTKEY] == true;
            arrRow.push(row);
        }
    }

    ItsGrid.SetStore('grid_PART', new Store('grid_PART', arrRow));
}

// 사진·첨부파일 조회 후 왼쪽 목록의 첨부 개수 맞춤
function ATT_LOAD(eqmRepKey) {
    var maria = new ItsMaria('EQM1001_R01', 'LIST_EQMREP_IMG');
    maria.AddParam('EQMREPKEY', eqmRepKey);
    maria.CallProc();
    if (maria.isError) {
        maria.ShowErrMsg();
        return new Store();
    }

    var attCnt = maria.store.Length();
    var imgCnt = maria.store.data.filter(function (file) {
        return ATT_KIND(file.FILENAME).cls == 'img';
    }).length;
    for (var i = 0; i < ItsGrid.Length('grid1'); i++) {
        if (ItsGrid.GetValue('grid1', i, 'EQMREPKEY') != eqmRepKey) {
            continue;
        }
        if (ItsGrid.GetValue('grid1', i, 'ATTCNT') != attCnt || ItsGrid.GetValue('grid1', i, 'IMGCNT') != imgCnt) {
            ItsGrid.SetValue('grid1', i, 'ATTCNT', attCnt);
            ItsGrid.SetValue('grid1', i, 'IMGCNT', imgCnt);
        }
        break;
    }
    return maria.store;
}

// 사진·첨부파일 목록 조회 (사진은 썸네일도 표시)
function REPIMG_LIST(eqmRepKey, selectFileKey) {
    var store = eqmRepKey ? ATT_LOAD(eqmRepKey) : new Store();
    arrRepImg = store.data;

    var selIdx = arrRepImg.length > 0 ? 0 : -1;
    var html = '';
    for (var i = 0; i < arrRepImg.length; i++) {
        var file = arrRepImg[i];
        var kind = ATT_KIND(file.FILENAME);
        file.KIND = kind.cls;
        file.EXT = kind.ext;
        file.FILETP = '<span class="att-tp ' + kind.cls + '">' + kind.nm + '</span>';
        if (file.FILEKEY == selectFileKey) {
            selIdx = i;
        }
        if (kind.cls == 'img') {
            html += '<div class="repimg-thumb" data-index="' + i + '"><img src="' + file.FILEURL + '" /></div>';
        }
    }

    $('#div_REPIMG_LIST').html(html);
    $('#spn_ATT_CNT').text('(' + arrRepImg.length + ')');
    $(ItsTab.Get('tab_WL').tabs[1].header).text('사진·첨부파일 (' + arrRepImg.length + ')');
    $('#spn_REPIMG_EMPTY').text(eqmRepKey ? '등록된 파일이 없습니다. [파일 등록]으로 추가하세요.' : '왼쪽 목록에서 공무작업일지를 선택하세요.');
    ItsGrid.SetStore('grid_ATT', store, selIdx);
    REPIMG_SELECT(selIdx);
}

// 파일명 확장자로 구분(사진·엑셀·PDF 등) 판별
function ATT_KIND(fileName) {
    var dot = (fileName || '').lastIndexOf('.');
    var ext = dot > -1 ? fileName.substring(dot + 1).toLowerCase() : '';
    if (/^(jpg|jpeg|png|gif|bmp|webp)$/.test(ext)) {
        return { cls: 'img', nm: '사진', ext: ext };
    }
    if (/^(xls|xlsx|xlsm|csv)$/.test(ext)) {
        return { cls: 'xls', nm: '엑셀', ext: ext };
    }
    if (ext == 'pdf') {
        return { cls: 'pdf', nm: 'PDF', ext: ext };
    }
    if (/^(doc|docx|hwp|hwpx|txt)$/.test(ext)) {
        return { cls: 'doc', nm: '문서', ext: ext };
    }
    if (/^(ppt|pptx)$/.test(ext)) {
        return { cls: 'ppt', nm: 'PPT', ext: ext };
    }
    return { cls: '', nm: '기타', ext: ext };
}

// 선택한 파일 미리보기 (사진은 이미지, 그 외는 파일 정보 + 다운로드)
function REPIMG_SELECT(index) {
    var $view = $('#spn_REPIMG_EMPTY').parent();
    $('#div_REPIMG_LIST .repimg-thumb').removeClass('on');
    $view.removeClass('mode-img mode-doc');
    attSelIdx = index;
    if (index < 0 || index >= arrRepImg.length) {
        attSelIdx = -1;
        ItsImage.Clear('img_REPIMG');
        $('#spn_ATT_NAME').text('');
        $('#spn_REPIMG_PAGE').hide();
        $view.addClass('empty');
        return;
    }

    var file = arrRepImg[index];
    $view.removeClass('empty');
    $('#spn_ATT_NAME').text(file.FILENAME);
    if (file.KIND == 'img') {
        var arrImgIdx = [];
        for (var i = 0; i < arrRepImg.length; i++) {
            if (arrRepImg[i].KIND == 'img') {
                arrImgIdx.push(i);
            }
        }
        $view.addClass('mode-img');
        $('#div_REPIMG_LIST .repimg-thumb[data-index="' + index + '"]').addClass('on');
        ItsImage.SetImage('img_REPIMG', file.FILEURL, file.FILEKEY);
        $('#spn_REPIMG_PAGE').text((arrImgIdx.indexOf(index) + 1) + ' / ' + arrImgIdx.length).show();
        return;
    }

    $view.addClass('mode-doc');
    ItsImage.Clear('img_REPIMG');
    $('#spn_REPIMG_PAGE').hide();
    $('#div_ATT_DOC_ICON').attr('class', 'att-doc-icon ' + file.KIND).text((file.EXT || 'FILE').toUpperCase());
    $('#div_ATT_DOC_NAME').text(file.FILENAME);
    $('#div_ATT_DOC_INFO').text(file.RTIME + ' · ' + file.EMPNM);
}

// 첨부파일 원본 파일명으로 다운로드 (같은 서버 경로로 받고, 안 되면 파일 주소로 받기)
function ATT_DOWN(index) {
    var file = arrRepImg[index];
    if (!file || !file.FILEURL) {
        ItsMsg.Alert('등록된 파일이 없습니다.');
        return;
    }

    var save = function (href) {
        var link = document.createElement('a');
        link.href = href;
        link.download = file.FILENAME;
        document.body.appendChild(link);
        link.click();
        document.body.removeChild(link);
    };
    fetch(file.FILEURL.replace(/^https?:\/\/[^\/]+\/+/, '/')).then(function (res) {
        if (!res.ok) {
            throw res.status;
        }
        return res.blob();
    }).then(function (blob) {
        var url = URL.createObjectURL(blob);
        save(url);
        setTimeout(function () { URL.revokeObjectURL(url); }, 1000);
    })['catch'](function () {
        save(file.FILEURL);
    });
}

// 사진은 크게 보기 팝업, 그 외 파일은 새 창으로 보기
function ATT_OPEN(index) {
    var file = arrRepImg[index];
    if (!file) {
        return;
    }
    if (file.KIND == 'img') {
        ItsImage.SetImage('big_img_REPIMG', file.FILEURL, file.FILEKEY);
        ItsPop.Open('pop_REPIMG');
        return;
    }
    window.open(file.FILEURL);
}

// 첨부파일 삭제
function REPIMG_DELETE(fileKey) {
    var eqmRepKey = wlKey.wl;
    if (!eqmRepKey || !fileKey) {
        return;
    }

    ItsMsg.Confirm('파일을 삭제하시겠습니까?', function () {
        var maria = new ItsMaria('EQM1001_R01', 'DELETE_EQMREP_IMG');
        maria.AddParam('EQMREPKEY', eqmRepKey);
        maria.AddParam('FILEKEY', fileKey);
        maria.CallProc();
        if (maria.isError) {
            maria.ShowErrMsg();
            return;
        }
        ItsFileManager.Clear('file_REPIMG');
        ItsFileManager.Delete('file_REPIMG', fileKey);
        ItsMsg.Toast(ItsMsg.CommonMsg.DeleteComplete());
        REPIMG_LIST(eqmRepKey);
    });
}

// 첨부파일 목록 행 선택 시 미리보기
ItsGrid.Event('grid_ATT').onSelect = function (rowIndex) {
    if (rowIndex == undefined || rowIndex == attSelIdx) {
        return;
    }
    REPIMG_SELECT(rowIndex);
};

// 첨부파일 목록 보기·받기·삭제 버튼
ItsGrid.Event('grid_ATT').onButtonClick = function (rowIndex, field) {
    if (field == 'OPEN_FILE') {
        ATT_OPEN(rowIndex);
    } else if (field == 'DOWN_FILE') {
        ATT_DOWN(rowIndex);
    } else if (field == 'DELETE_FILE') {
        REPIMG_DELETE(ItsGrid.GetValue('grid_ATT', rowIndex, 'FILEKEY'));
    }
};

// 미리보기 [다운로드] 버튼
ItsButton.Event('btn_ATT_DOWN').onClick = function () {
    ATT_DOWN(attSelIdx);
};

// 첨부파일 선택창 열기 (사진·엑셀 등 모든 파일)
ItsButton.Event('btn_REPIMG_ADD').onClick = function () {
    repImgUploadKey = wlKey.wl;
    if (!repImgUploadKey) {
        ItsMsg.Toast('왼쪽 목록에서 공무작업일지를 선택하세요.');
        return;
    }
    ItsFileManager.Clear('file_REPIMG');
    document.getElementById('file_REPIMGex_filename').click();
};

// 선택한 파일 자동 업로드
ItsFileManager.Event('file_REPIMG').onFileChange = function (id) {
    if (document.getElementById(id + 'ex_filename').files.length < 1) {
        return;
    }
    ItsFileManager.Upload(id);
};

// 업로드 완료된 파일 DB 연결
ItsFileManager.Event('file_REPIMG').onUpload = function (id, fileKey) {
    ItsFileManager.Clear(id);

    var maria = new ItsMaria('EQM1001_R01', 'ADD_EQMREP_IMG');
    maria.AddParam('EQMREPKEY', repImgUploadKey);
    maria.AddParam('FILEKEY', fileKey);
    maria.CallProc();
    if (maria.isError) {
        maria.ShowErrMsg();
        ItsFileManager.Delete(id, fileKey);
        return;
    }

    ItsMsg.Toast(ItsMsg.CommonMsg.SaveComplete());
    if (repImgUploadKey == wlKey.wl) {
        REPIMG_LIST(repImgUploadKey, fileKey);
    } else {
        ATT_LOAD(repImgUploadKey);
    }
};

// 사진 크게 보기 팝업 화면 높이 맞춤
ItsPop.Event('pop_REPIMG').onPopOpened = function () {
    POP_FIT('pop_REPIMG');
};

// 미리보기 사진 클릭 시 크게 보기 팝업 열기
ItsImage.Event('img_REPIMG').onClick = function (url, key) {
    if (!key) {
        return;
    }
    ItsImage.SetImage('big_img_REPIMG', url, key);
    ItsPop.Open('pop_REPIMG');
};
