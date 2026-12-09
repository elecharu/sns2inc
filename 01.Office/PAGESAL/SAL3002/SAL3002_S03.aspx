<%-- SAL3002_S03: 영업관리 ▶ 재고 입출고 조회 (일일 마감) --%>

<%-- PAGE --%>
<%@ Page Title="" Language="C#" MasterPageFile="~/Common/Master/MasterBase.master" AutoEventWireup="true" CodeFile="SAL3002_S03.aspx.cs" Inherits="SAL3002_S03" %>

<%-- HEAD --%>
<asp:Content ContentPlaceHolderID="CPH_HEAD" runat="Server">
    <script type="text/javascript" src="SAL3002_S03.js?ver=<%= BasePage.srcVersion %>"></script>
</asp:Content>

<%-- SEARCH --%>
<asp:Content ContentPlaceHolderID="CPH_SEARCH" runat="Server">
    <Its:div runat="server" Type="SearchPanel" ID="sdiv1">
        <Its:dateRange runat="server" Label="조회기간" ID="dr_DATE" FieldFrom="SDATE" FieldTo="EDATE" />
        <%-- 2026-12-09 조회조건 구분·품목·LOT번호 (LOT번호는 글자가 들어 있는 LOT 모두) --%>
        <Its:combo runat="server" Label="구분" ID="cmb_GUBUN" Field="GUBUN" GPCD="*INOUT_GUBUN_FAC2" />
        <Its:find runat="server" Label="품목" ID="find_ITEMID" Field="ITEMID" GPCD="ITEMID" REF03="07" NameWidth="150" />
        <Its:text runat="server" Label="LOT번호(*)" ID="txt_LOTKEY" Field="LOTKEY" />
    </Its:div>
</asp:Content>

<%-- BODY --%>
<asp:Content ContentPlaceHolderID="CPH_BODY" runat="Server">
    <Its:div runat="server" Type="SplitSingle">
        <Its:grid runat="server" ID="grid1" />
    </Its:div>
</asp:Content>

<%-- POP --%>
<%-- 2026-12-02 [인쇄] → 인쇄 항목 선택: 왼쪽 체크(구분·수량 고정), 오른쪽 미리보기(체크할 때마다 그리드 자료로 바로 묶어 보여줌) --%>
<asp:Content ContentPlaceHolderID="CPH_POP" runat="server">
    <%-- 2026-12-02 폭 1100 → 1500 (미리보기 표 가로 스크롤 없게, 표는 폭 100% + 긴 글자 줄바꿈) --%>
    <Its:pop runat="server" ID="pop_PRINT" Type="common" Title="인쇄 항목 선택" Width="1500" Height="580">
        <Its:div runat="server" Type="SplitSingle" ID="pdiv_PRINT">
            <div style="display:flex; height:100%; box-sizing:border-box;">
                <div style="width:170px; padding:12px 10px; border-right:1px solid #ddd; box-sizing:border-box;">
                    <div style="font-weight:bold; margin-bottom:8px;">인쇄 항목</div>
                    <div id="printColList" style="line-height:28px;">
                        <label><input type="checkbox" checked="checked" disabled="disabled" /> 구분 (고정)</label><br />
                        <label><input type="checkbox" class="chk-printcol" value="IODATE" /> 일자</label><br />
                        <label><input type="checkbox" class="chk-printcol" value="CUSTNM" /> 거래처명</label><br />
                        <label><input type="checkbox" class="chk-printcol" value="DOCNO" /> 명세서번호</label><br />
                        <label><input type="checkbox" class="chk-printcol" value="ITEMCD" /> 품목코드</label><br />
                        <label><input type="checkbox" class="chk-printcol" value="ITEMNM" /> 품목명</label><br />
                        <label><input type="checkbox" class="chk-printcol" value="ITEMSPEC" /> 규격</label><br />
                        <label><input type="checkbox" class="chk-printcol" value="LOTKEY" /> 로트번호</label><br />
                        <label><input type="checkbox" checked="checked" disabled="disabled" /> 수량 (고정)</label><br />
                        <label><input type="checkbox" class="chk-printcol" value="TESTQTY" /> 시편수량</label>
                    </div>
                    <div style="margin-top:16px;">
                        <Its:button runat="server" Label="인쇄" ID="btn_PRINT_GO" BackColor="CustomButton2" Width="140" />
                    </div>
                    <div style="margin-top:6px;">
                        <Its:button runat="server" Label="닫기" ID="btn_PRINT_CLOSE" BackColor="CustomButton3" Width="140" />
                    </div>
                </div>
                <div style="flex:1; padding:10px 12px; overflow:auto; box-sizing:border-box;">
                    <div id="printPreviewInfo" style="margin-bottom:6px; color:#555;"></div>
                    <div id="printPreview"></div>
                </div>
            </div>
        </Its:div>
    </Its:pop>
</asp:Content>
