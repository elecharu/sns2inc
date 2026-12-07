<%-- PAGE --%>
<%@ Page Title="" Language="C#" MasterPageFile="~/Common/Master/MasterBase.master" AutoEventWireup="true" CodeFile="EQM1001_R01.aspx.cs" Inherits="EQM1001_R01" %>

<%-- HEAD --%>
<asp:Content ContentPlaceHolderID="CPH_HEAD" runat="Server">
    <script type="text/javascript" src="EQM1001_R01.js?ver=<%= BasePage.srcVersion %>"></script>
    <style>
        .att-box { display: flex; gap: 10px; height: 100%; padding: 10px 12px; box-sizing: border-box; background: #f4f6f9; white-space: normal; }
        .att-list, .att-view { display: flex; flex-direction: column; min-width: 0; min-height: 0; background: #fff; border: 1px solid #e1e6ed; border-radius: 6px; overflow: hidden; }
        .att-list { flex: 1 0 540px; }
        .att-view { flex: 0 1 420px; min-width: 280px; padding: 0 10px; }
        .att-hd { flex: 0 0 auto; height: 34px; line-height: 34px; padding: 0 12px; border-bottom: 1px solid #eef1f5; font-weight: bold; color: #1f3b63; white-space: nowrap; overflow: hidden; }
        .att-hd .ItsButton { margin-top: 5px; line-height: normal; }
        .att-view .att-hd { margin: 0 -10px; }
        .att-cnt { margin-left: 4px; color: #378add; }
        .att-name { margin-left: 8px; font-weight: normal; color: #8a96a3; }
        .att-grid { flex: 1; min-height: 0; }
        .att-grid .ItsGrid { height: 100%; border: none; }
        .att-tp { display: inline-block; width: 38px; height: 17px; line-height: 17px; border-radius: 3px; background: #7a8594; color: #fff; font-size: 11px; font-weight: bold; text-align: center; }
        .att-tp.img { background: #2f9e6e; }
        .att-tp.xls { background: #1d6f42; }
        .att-tp.pdf { background: #d04437; }
        .att-tp.doc { background: #2b579a; }
        .att-tp.ppt { background: #c43e1c; }
        .repimg-view { position: relative; flex: 1; min-height: 0; margin-top: 10px; border: 1px solid #eee; border-radius: 4px; background: #fafafa; }
        .att-img, .att-doc { display: none; position: absolute; top: 0; left: 0; right: 0; bottom: 0; }
        .repimg-view.mode-img .att-img, .repimg-view.mode-doc .att-doc { display: flex; }
        .att-img > div { width: 100% !important; height: 100% !important; line-height: normal !important; display: flex; align-items: center; justify-content: center; }
        .att-img img { cursor: zoom-in; }
        .att-doc { flex-direction: column; align-items: center; justify-content: center; gap: 10px; }
        .att-doc-icon { width: 110px; height: 136px; line-height: 136px; border-radius: 6px; background: #7a8594; color: #fff; font-size: 24px; font-weight: bold; text-align: center; }
        .att-doc-icon.xls { background: #1d6f42; }
        .att-doc-icon.pdf { background: #d04437; }
        .att-doc-icon.doc { background: #2b579a; }
        .att-doc-icon.ppt { background: #c43e1c; }
        .att-doc-name { max-width: 90%; font-size: 13px; font-weight: bold; color: #333; text-align: center; word-break: break-all; }
        .att-doc-info { color: #8a96a3; }
        .att-doc .ItsButton { float: none !important; margin: 0 !important; }
        .repimg-page { display: none; position: absolute; top: 6px; left: 8px; z-index: 1; padding: 1px 6px; border-radius: 3px; background: #e6f1fb; color: #0c447c; font-size: 11px; }
        .repimg-list { display: flex; flex-wrap: nowrap; gap: 10px; flex: 0 0 auto; padding: 4px 2px 6px 2px; overflow-x: auto; overflow-y: hidden; box-sizing: border-box; }
        .repimg-thumb { position: relative; flex: 0 0 auto; width: 54px; height: 54px; margin-top: 6px; border: 1px solid #bbb; border-radius: 3px; background: #fff; cursor: pointer; box-sizing: border-box; }
        .repimg-thumb img { width: 100%; height: 100%; object-fit: cover; border-radius: 2px; }
        .repimg-thumb.on { border: 2px solid #378add; }
        .repimg-empty { display: none; position: absolute; top: 50%; left: 0; right: 0; transform: translateY(-50%); color: #999; font-size: 13px; text-align: center; }
        .repimg-view.empty .att-img, .repimg-view.empty .att-doc { display: none; }
        .repimg-view.empty .repimg-empty { display: block; }
        #file_REPIMG { display: none !important; }
        #pop_REPIMG { overflow: auto; }
        .wl-body { height: 100%; overflow-y: auto; overflow-x: hidden; padding: 10px; box-sizing: border-box; background: #f4f6f9; }
        .wl-pop { height: calc(100% - 52px); }
        .wl-cols { display: flex; flex-wrap: wrap; align-items: flex-start; gap: 0 8px; }
        .wl-col-l { flex: 0 0 760px; min-width: 0; }
        .wl-col-r { flex: 1 1 220px; min-width: 0; }
        #tdiv1 .wl-col-l { flex-basis: 660px; }
        #pp_div1 { margin-bottom: 8px; }
        .wl-card { background: #fff; border: 1px solid #e1e6ed; border-radius: 6px; padding: 0 14px 12px 14px; margin-bottom: 8px; overflow: hidden; }
        .wl-card-hd { margin: 0 -14px 8px -14px; padding: 0 14px; height: 32px; line-height: 32px; border-bottom: 1px solid #eef1f5; font-weight: bold; color: #1f3b63; }
        .wl-card-hd .ItsButton { margin-top: 4px; line-height: normal; }
        .wl-no { display: inline-block; width: 20px; height: 20px; line-height: 20px; margin-right: 8px; border-radius: 50%; background: #378add; color: #fff; font-size: 11px; text-align: center; vertical-align: 1px; }
        .wl-sub { clear: both; height: 28px; line-height: 28px; margin-top: 6px; padding-top: 4px; border-top: 1px dashed #e1e6ed; font-weight: bold; color: #1f3b63; }
        .wl-sub .ItsButton { margin-top: 2px; line-height: normal; }
        .wl-grid { clear: both; height: 134px; margin-top: 4px; }
        .wl-grid-emp { width: 440px; height: 110px; }
        .wl-pop .wl-grid { height: 110px; }
        .wl-pop .wl-grid-emp { height: 90px; }
        .wl-body div.ItsTextArea { float: none !important; display: block; width: 100%; }
        .wl-body div.ItsTextArea_table { display: block; width: 100%; }
        .wl-body div.ItsTextArea_table > span { display: none; }
        .wl-body div.ItsTextArea_table > textarea { width: 100% !important; border-radius: 4px; line-height: 18px; }
        #bdiv2 { position: relative; }
        .wl-tabinfo { position: absolute; top: 0; right: 14px; z-index: 2; height: 34px; line-height: 34px; white-space: nowrap; pointer-events: none; }
        .wl-key { font-weight: bold; color: #378add; }
        .wl-note { margin-left: 8px; font-size: 12px; color: #8a96a3; }
    </style>
</asp:Content>

<%-- SEARCH PANEL --%>
<asp:Content ContentPlaceHolderID="CPH_SEARCH" runat="Server">
    <Its:div runat="server" ID="sdiv1" Type="SearchPanel">
        <Its:dateRange runat="server" Label="등록일자" ID="date_SEARCH" FieldFrom="SDATE" FieldTo="EDATE" LabelWidth="56" />
        <Its:combo runat="server" Label="작업장" ID="cmb_LINECD" Field="LINECD" GPCD="*LINECD" REF01="07" LabelWidth="46" InputWidth="60" />
        <Its:combo runat="server" Label="공정" ID="cmb_EQMTP" Field="EQMTP" GPCD="*EQMTP" LabelWidth="34" InputWidth="50" />
        <Its:combo runat="server" Label="라인" ID="cmb_EQMGROUP1" Field="EQMGROUP1" GPCD="*EQMGROUP1" LabelWidth="34" InputWidth="50" />
        <Its:find runat="server" Label="설비코드" ID="find_code" GPCD="EQMCD" Field="EQMCD" LabelWidth="56" InputWidth="80" NameWidth="120"/>
        <Its:find runat="server" Label="작업자" ID="find_EMP" GPCD="EMPCD" Field="EMPCD" LabelWidth="46" InputWidth="90" NameWidth="80" />
        <Its:button runat="server" Label="공무작업일지 인쇄" ID="sdiv1_btn_PRINT" MarginLeft="10" BackColor="CustomButton2" />
    </Its:div>
</asp:Content>

<%-- BODY --%>
<asp:Content ContentPlaceHolderID="CPH_BODY" runat="Server">
    <%-- 왼쪽: 공무작업일지 목록, 오른쪽: 탭 [공무작업일지] [사진·첨부파일] --%>
    <Its:div runat="server" Type="SplitLeft" ID="bdiv1" LeftWidthPc="35">
        <Its:grid runat="server" ID="grid1"/>
    </Its:div>

    <Its:split runat="server" Type="Vertical" />

    <%-- 공무작업일지 수정 = 왼쪽에서 선택한 작성된 공무작업일지 수정, 툴바 [저장] (새 작성은 [추가] → 등록 팝업) --%>
    <Its:div runat="server" Type="SplitRight" ID="bdiv2">
        <div class="wl-tabinfo">
            <span id="spn_WL_KEY" class="wl-key"></span>
            <span id="spn_WL_NOTE" class="wl-note">왼쪽 목록에서 공무작업일지를 선택하세요.</span>
        </div>
        <Its:tab runat="server" ID="tab_WL">
            <Its:div runat="server" Type="SplitSingle" TabTitle="공무작업일지" ID="tdiv1">
                <div class="wl-body">
                    <div class="wl-cols">
                        <div class="wl-col-l">
                            <Its:div runat="server" Type="BasicBlock" ID="wl_div1">
                                <div class="wl-card">
                                    <div class="wl-card-hd"><span class="wl-no">1</span>기본정보</div>
                                    <Its:find runat="server" Label="설비코드" ID="wl_find_EQMCD" Field="EQMCD" GPCD="EQMCD" LabelWidth="60" InputWidth="100" NameWidth="200" ReadOnly="true" />
                                    <Its:combo runat="server" Label="작업구분" ID="wl_cmb_WORKTP" Field="WORKTP" GPCD="@FM300" LabelWidth="60" InputWidth="140" Required="true" />
                                    <Its:newline runat="server" />
                                    <Its:combo runat="server" Label="고장유형" ID="wl_cmb_FAILTP" Field="FAILTP" GPCD="@FM307" LabelWidth="60" InputWidth="90" />
                                    <Its:combo runat="server" Label="고장부위" ID="wl_cmb_FAILPART" Field="FAILPART" GPCD="@FAILPART_SORT" LabelWidth="60" InputWidth="140" />
                                    <Its:combo runat="server" Label="중단구분" ID="wl_cmb_STOPTP" Field="STOPTP" GPCD="@FM304" LabelWidth="60" InputWidth="90" />
                                </div>
                            </Its:div>

                            <Its:div runat="server" Type="BasicBlock" ID="wl_div2">
                                <div class="wl-card">
                                    <div class="wl-card-hd"><span class="wl-no">2</span>발생 및 조치 시간 · 작업자</div>
                                    <Its:date runat="server" Label="수리시작" ID="wl_date_REPSDAY" Field="REPSDAY" LabelWidth="60" Value="" ReadOnly="true" />
                                    <Its:text runat="server" HiddenLabel="true" ID="wl_txt_REPSTIME" Field="REPSTIME" InputWidth="60" Type="hhmm" ReadOnly="true" />
                                    <Its:date runat="server" Label="수리종료" ID="wl_date_REPEDAY" Field="REPEDAY" LabelWidth="60" Value="" ReadOnly="true" />
                                    <Its:text runat="server" HiddenLabel="true" ID="wl_txt_REPETIME" Field="REPETIME" InputWidth="60" Type="hhmm" ReadOnly="true" />
                                    <Its:num runat="server" Label="수리시간(분)" ID="wl_num_REPMIN" Field="REPMIN" LabelWidth="70" Value="0" ReadOnly="true" InputWidth="70" />
                                    <Its:newline runat="server" />
                                    <Its:date runat="server" Label="비가동발생" ID="wl_date_NONSDAY" Field="NONSDAY" LabelWidth="60" Value="" ReadOnly="true" />
                                    <Its:text runat="server" HiddenLabel="true" ID="wl_txt_NONSTIME" Field="NONSTIME" InputWidth="60" Type="hhmm" ReadOnly="true" />
                                    <Its:date runat="server" Label="비가동종료" ID="wl_date_NONEDAY" Field="NONEDAY" LabelWidth="60" Value="" ReadOnly="true" />
                                    <Its:text runat="server" HiddenLabel="true" ID="wl_txt_NONETIME" Field="NONETIME" InputWidth="60" Type="hhmm" ReadOnly="true" />
                                    <Its:num runat="server" Label="정지시간(분)" ID="wl_num_STOPMIN" Field="STOPMIN" LabelWidth="70" Value="0" ReadOnly="true" InputWidth="70" />
                                    <Its:newline runat="server" />
                                    <Its:text runat="server" Label="비가동명" ID="wl_txt_NONINFO" Field="NONINFO" LabelWidth="60" InputWidth="210" ReadOnly="true" />
                                    <Its:text runat="server" Label="비가동키" ID="wl_txt_PRDNONKEY" Field="PRDNONKEY" Hidden="true" />

                                    <div class="wl-sub">
                                        <span>작업자</span>
                                        <Its:button runat="server" Label="행삭제" ID="wl_btn_EMPDEL" Float="right" MarginLeft="6" BackColor="CustomButton3" />
                                        <Its:button runat="server" Label="행추가" ID="wl_btn_EMPADD" Float="right" BackColor="CustomButton2" />
                                    </div>
                                    <div class="wl-grid wl-grid-emp"><Its:grid runat="server" ID="wl_grid_EMP" Height="110" /></div>
                                </div>
                            </Its:div>

                            <div class="wl-card">
                                <div class="wl-card-hd"><span class="wl-no">6</span>사용 자재 / 부품
                                    <Its:button runat="server" Label="행삭제" ID="wl_btn_PARTDEL" Float="right" MarginLeft="6" BackColor="CustomButton3" />
                                    <Its:button runat="server" Label="스페셜 부품 추가" ID="wl_btn_PARTSP" Float="right" MarginLeft="6" BackColor="CustomButton2" />
                                    <Its:button runat="server" Label="부품 선택" ID="wl_btn_PART" Float="right" BackColor="CustomButton2" />
                                </div>
                                <div class="wl-grid"><Its:grid runat="server" ID="wl_grid_PART" Height="134" /></div>
                            </div>
                        </div>

                        <div class="wl-col-r">
                            <Its:div runat="server" Type="BasicBlock" ID="wl_div3">
                                <div class="wl-card">
                                    <div class="wl-card-hd"><span class="wl-no">3</span>고장현상 / 작업내용</div>
                                    <Its:textarea runat="server" HiddenLabel="true" ID="wl_txtarea_MALFUNCTION" Field="MALFUNCTION" InputHeight="80" />
                                </div>
                                <div class="wl-card">
                                    <div class="wl-card-hd"><span class="wl-no">4</span>원인분석</div>
                                    <Its:textarea runat="server" HiddenLabel="true" ID="wl_txtarea_CAUSE" Field="CAUSE" InputHeight="80" />
                                </div>
                                <div class="wl-card">
                                    <div class="wl-card-hd"><span class="wl-no">5</span>조치내역</div>
                                    <Its:textarea runat="server" HiddenLabel="true" ID="wl_txtarea_HANDLE" Field="HANDLE" InputHeight="80" />
                                </div>
                            </Its:div>

                            <Its:div runat="server" Type="BasicBlock" ID="wl_div4">
                                <div class="wl-card">
                                    <div class="wl-card-hd"><span class="wl-no">7</span>특이사항 및 재발방지대책</div>
                                    <Its:textarea runat="server" HiddenLabel="true" ID="wl_txtarea_PREVENT" Field="PREVENT" InputHeight="80" />
                                </div>
                            </Its:div>
                        </div>
                    </div>
                </div>
            </Its:div>

            <%-- 사진·첨부파일 (편집 중인 공무작업일지의 사진·엑셀 등 첨부파일) --%>
            <Its:div runat="server" Type="SplitSingle" TabTitle="사진·첨부파일 (0)" ID="tdiv2">
                <div class="att-box">
                    <div class="att-list">
                        <div class="att-hd">첨부파일 목록<span id="spn_ATT_CNT" class="att-cnt"></span>
                            <Its:button runat="server" Label="파일 등록" ID="btn_REPIMG_ADD" Float="right" BackColor="CustomButton2" />
                            <Its:fileManager runat="server" StyleType="simple" FileType="basic" ID="file_REPIMG" />
                        </div>
                        <div class="att-grid"><Its:grid runat="server" ID="grid_ATT" /></div>
                    </div>
                    <div class="att-view">
                        <div class="att-hd">미리보기<span id="spn_ATT_NAME" class="att-name"></span></div>
                        <div class="repimg-view empty">
                            <span id="spn_REPIMG_PAGE" class="repimg-page"></span>
                            <span id="spn_REPIMG_EMPTY" class="repimg-empty"></span>
                            <div class="att-img"><Its:img runat="server" ID="img_REPIMG" Width="300" Height="200" /></div>
                            <div class="att-doc">
                                <div id="div_ATT_DOC_ICON" class="att-doc-icon"></div>
                                <div id="div_ATT_DOC_NAME" class="att-doc-name"></div>
                                <div id="div_ATT_DOC_INFO" class="att-doc-info"></div>
                                <Its:button runat="server" Label="다운로드" ID="btn_ATT_DOWN" BackColor="CustomButton2" />
                            </div>
                        </div>
                        <div id="div_REPIMG_LIST" class="repimg-list"></div>
                    </div>
                </div>
            </Its:div>
        </Its:tab>
    </Its:div>
</asp:Content>

<%-- POP --%>
<asp:Content ContentPlaceHolderID="CPH_POP" runat="server">
    <%-- 공무작업일지 등록 ([추가] → 수리 기록 선택 → 작성, 설비·수리시작/종료·비가동은 수리 기록 값 표시만) --%>
    <Its:pop runat="server" Type="add" ID="pop1" Title="공무작업일지 등록" Width="1480" Height="623">
        <div class="wl-body wl-pop">
            <div class="wl-cols">
                <div class="wl-col-l">
                    <Its:div runat="server" Type="BasicBlock" ID="pop1_div1">
                        <div class="wl-card">
                            <div class="wl-card-hd"><span class="wl-no">1</span>기본정보</div>
                            <Its:find runat="server" Label="설비코드" ID="pop1_find_EQMCD" Field="EQMCD" GPCD="EQMCD" InputWidth="100" NameWidth="210" ReadOnly="true" />
                            <Its:combo runat="server" Label="작업구분" ID="pop1_cmb_WORKTP" Field="WORKTP" GPCD="@FM300" InputWidth="150" Required="true" />
                            <Its:newline runat="server" />
                            <Its:combo runat="server" Label="고장유형" ID="pop1_cmb_FAILTP" Field="FAILTP" GPCD="@FM307" InputWidth="90" />
                            <Its:combo runat="server" Label="고장부위" ID="pop1_cmb_FAILPART" Field="FAILPART" GPCD="@FAILPART_SORT" InputWidth="140" />
                            <Its:combo runat="server" Label="중단구분" ID="pop1_cmb_STOPTP" Field="STOPTP" GPCD="@FM304" InputWidth="90" />
                        </div>
                    </Its:div>

                    <Its:div runat="server" Type="BasicBlock" ID="pop1_div2">
                        <div class="wl-card">
                            <div class="wl-card-hd"><span class="wl-no">2</span>발생 및 조치 시간 · 작업자</div>
                            <Its:date runat="server" Label="수리시작" ID="pop1_date_REPSDAY" Field="REPSDAY" Value="" ReadOnly="true" />
                            <Its:text runat="server" HiddenLabel="true" ID="pop1_txt_REPSTIME" Field="REPSTIME" InputWidth="60" Type="hhmm" ReadOnly="true" />
                            <Its:date runat="server" Label="수리종료" ID="pop1_date_REPEDAY" Field="REPEDAY" Value="" ReadOnly="true" />
                            <Its:text runat="server" HiddenLabel="true" ID="pop1_txt_REPETIME" Field="REPETIME" InputWidth="60" Type="hhmm" ReadOnly="true" />
                            <Its:num runat="server" Label="수리시간(분)" ID="pop1_num_REPMIN" Field="REPMIN" Value="0" ReadOnly="true" InputWidth="70" />
                            <Its:newline runat="server" />
                            <Its:date runat="server" Label="비가동발생" ID="pop1_date_NONSDAY" Field="NONSDAY" Value="" ReadOnly="true" />
                            <Its:text runat="server" HiddenLabel="true" ID="pop1_txt_NONSTIME" Field="NONSTIME" InputWidth="60" Type="hhmm" ReadOnly="true" />
                            <Its:date runat="server" Label="비가동종료" ID="pop1_date_NONEDAY" Field="NONEDAY" Value="" ReadOnly="true" />
                            <Its:text runat="server" HiddenLabel="true" ID="pop1_txt_NONETIME" Field="NONETIME" InputWidth="60" Type="hhmm" ReadOnly="true" />
                            <Its:num runat="server" Label="정지시간(분)" ID="pop1_num_STOPMIN" Field="STOPMIN" Value="0" ReadOnly="true" InputWidth="70" />
                            <Its:newline runat="server" />
                            <Its:text runat="server" Label="비가동명" ID="pop1_txt_NONINFO" Field="NONINFO" InputWidth="210" ReadOnly="true" />
                            <Its:text runat="server" Label="비가동키" ID="pop1_txt_PRDNONKEY" Field="PRDNONKEY" Hidden="true" />

                            <div class="wl-sub">
                                <span>작업자</span>
                                <Its:button runat="server" Label="행삭제" ID="pop1_btn_EMPDEL" Float="right" MarginLeft="6" BackColor="CustomButton3" />
                                <Its:button runat="server" Label="행추가" ID="pop1_btn_EMPADD" Float="right" BackColor="CustomButton2" />
                            </div>
                            <div class="wl-grid wl-grid-emp"><Its:grid runat="server" ID="pop1_grid_EMP" Height="90" /></div>
                        </div>
                    </Its:div>

                    <div class="wl-card">
                        <div class="wl-card-hd"><span class="wl-no">6</span>사용 자재 / 부품
                            <Its:button runat="server" Label="행삭제" ID="pop1_btn_PARTDEL" Float="right" MarginLeft="6" BackColor="CustomButton3" />
                            <Its:button runat="server" Label="스페셜 부품 추가" ID="pop1_btn_PARTSP" Float="right" MarginLeft="6" BackColor="CustomButton2" />
                            <Its:button runat="server" Label="부품 선택" ID="pop1_btn_PART" Float="right" BackColor="CustomButton2" />
                        </div>
                        <div class="wl-grid"><Its:grid runat="server" ID="pop1_grid_PART" Height="110" /></div>
                    </div>
                </div>

                <div class="wl-col-r">
                    <Its:div runat="server" Type="BasicBlock" ID="pop1_div3">
                        <div class="wl-card">
                            <div class="wl-card-hd"><span class="wl-no">3</span>고장현상 / 작업내용</div>
                            <Its:textarea runat="server" HiddenLabel="true" ID="pop1_txtarea_MALFUNCTION" Field="MALFUNCTION" InputHeight="70" />
                        </div>
                        <div class="wl-card">
                            <div class="wl-card-hd"><span class="wl-no">4</span>원인분석</div>
                            <Its:textarea runat="server" HiddenLabel="true" ID="pop1_txtarea_CAUSE" Field="CAUSE" InputHeight="70" />
                        </div>
                        <div class="wl-card">
                            <div class="wl-card-hd"><span class="wl-no">5</span>조치내역</div>
                            <Its:textarea runat="server" HiddenLabel="true" ID="pop1_txtarea_HANDLE" Field="HANDLE" InputHeight="70" />
                        </div>
                    </Its:div>

                    <Its:div runat="server" Type="BasicBlock" ID="pop1_div4">
                        <div class="wl-card">
                            <div class="wl-card-hd"><span class="wl-no">7</span>특이사항 및 재발방지대책</div>
                            <Its:textarea runat="server" HiddenLabel="true" ID="pop1_txtarea_PREVENT" Field="PREVENT" InputHeight="70" />
                        </div>
                    </Its:div>
                </div>
            </div>
        </div>
    </Its:pop>

    <%-- 공무작업일지 등록할 수리 기록 선택 (수리가 끝났고 작업일지 미작성, 수리종료일이 조회기간 안) --%>
    <Its:pop runat="server" Type="add" ID="pop_REPSEL" Title="공무작업일지 등록 - 수리 기록 선택" AddBtnName="선택" Width="1100" Height="480">
        <Its:div runat="server" Type="SplitSingle">
            <Its:grid runat="server" ID="grid_REPSEL" Height="380" />
        </Its:div>
    </Its:pop>

    <%-- 공무작업일지 부품 선택 (부품 출고이력: 수리시작일 ~ 수리종료일에 수리 설비로 출고된 부품) --%>
    <Its:pop runat="server" Type="add" ID="pop_PART" Title="부품 선택" AddBtnName="선택 추가" Width="1100" Height="600">
        <Its:div runat="server" Type="BasicBlock" ID="pp_div1">
            <Its:text runat="server" Label="검색어" ID="pp_txt_KEYWORD" Field="PARTKEYWORD" InputWidth="280" />
        </Its:div>
        <div id="div_PART_GRID"><Its:grid runat="server" ID="grid_PART" Height="430" /></div>
    </Its:pop>

    <Its:pop runat="server" ID="pop_REPIMG" Title="사진 크게 보기" Width="650">
        <Its:div runat="server" Type="BorderBlock">
            <Its:img runat="server" ID="big_img_REPIMG" Height="600" Width="600" />
        </Its:div>
    </Its:pop>
</asp:Content>