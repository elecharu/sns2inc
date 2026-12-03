

<%-- PAGE --%>
<%@ Page Title="" Language="C#" MasterPageFile="~/Common/Master/MasterBase.master" AutoEventWireup="true" CodeFile="PRD1001_R02.aspx.cs" Inherits="PRD1001_R02" %>

<%-- HEAD --%>
<asp:Content ContentPlaceHolderID="CPH_HEAD" runat="Server">
    <script type="text/javascript" src="PRD1001_R02.js?ver=<%= BasePage.srcVersion %>"></script>
</asp:Content>

<asp:Content ContentPlaceHolderID="CPH_CUSTOM_BUTTON" runat="server">
</asp:Content>

<%-- SEARCH PANEL --%>
<asp:Content ContentPlaceHolderID="CPH_SEARCH" runat="Server">
    <Its:div runat="server" Type="SearchPanel" ID="sdiv1">        
        <Its:dateRange runat="server" Label="조회일자" FieldFrom="SDATE" FieldTo="EDATE" ID="dateR"/>
        <%-- 2026-12-02 기준월: 월생산계획·월생산수량 등은 이 달, 저장도 이 달 일자만 (조회일자는 월이 달라도 됨, 최대 31일) --%>
        <Its:month runat="server" Label="기준월" Field="BASEMONTH" ID="month_BASEMONTH" InputWidth="80"/>
        <%--<Its:combo runat="server" Label="법인" InputWidth="130" Field="COMPANYCD" GPCD="COMPANYCD" ID="sdiv1_cmb_COMPANYCD" />--%>
        <Its:combo runat="server" Label="공장" Field="FACTORYCD" GPCD="FACTORYCD" ID="sdiv1_cmb_FACTORYCD" ReadOnly="true" Value="07"/>        
        <Its:find runat="server" Label="품목코드" Field="ITEMID" GPCD="ITEMID" ID="sdiv1_find_ITEMID" />
        <Its:button runat="server" Label="1S수량 입력" BackColor="CustomButton" ID="btn_INPUT_ONESQTY"/>
        <Its:button runat="server" Label="계획정지 입력" BackColor="CustomButton3" ID="btn_INPUT_PLANSTOP"/>
    </Its:div>
</asp:Content>

<%-- BODY --%>
<asp:Content ContentPlaceHolderID="CPH_BODY" runat="Server">
    <Its:div runat="server" Type="SplitSingle">
        <Its:grid runat="server" ID="grid1" />
    </Its:div>
</asp:Content>


<%-- POP --%>
<asp:Content ContentPlaceHolderID="CPH_POP" runat="Server">
    <Its:pop runat="server" ID="pop_ADDPLAN" Type="common" Title="추가생산계획" Width="370" Height="230">
        <Its:div runat="server" Type="SplitSingle" ID="pdiv1">
            <Its:month runat="server" Label="추가월" Field="ADDMONTH" InputWidth="98" MarginLeft="20" MarginTop="15" ID="month_ADDMONTH"/>
            <Its:newline runat="server" />
            <Its:num runat="server" Label="추가생산계획수량" Field="ADDPLANQTY" InputWidth="98" MarginLeft="20" MarginTop="10"/>
            <Its:newline runat="server" />
            <Its:text runat="server" Label="추가사유" Field="ADDWHY" InputWidth="228" MarginLeft="20" MarginTop="10"/>
            <Its:newline runat="server" />
            <Its:find runat="server" Label="추가자" Field="EMPCD"  GPCD="EMPCD" InputWidth="100" MarginLeft="20" MarginTop="10"/>
            <Its:newline runat="server" />
            <Its:button runat="server" Label="등록" ID="btn_ADDPLAN" BackColor="CustomButton2" Width="130" Height="30" MarginLeft="112" MarginTop="12"/>
        </Its:div>
    </Its:pop>

    <%-- 2026-12-03 [인쇄] → 인쇄 항목 선택: 왼쪽 체크(주간합계·일자 고정), 오른쪽 미리보기(그리드 자료). SAL3002_S03 과 같은 모양 --%>
    <Its:pop runat="server" ID="pop_PRINT" Type="common" Title="인쇄 항목 선택" Width="1500" Height="640">
        <Its:div runat="server" Type="SplitSingle" ID="pdiv_PRINT">
            <div style="display:flex; height:100%; box-sizing:border-box;">
                <div style="width:180px; padding:12px 10px; border-right:1px solid #ddd; box-sizing:border-box; overflow:auto;">
                    <div style="font-weight:bold; margin-bottom:8px;">인쇄 항목</div>
                    <div id="printColList" style="line-height:24px;">
                        <label><input type="checkbox" class="chk-printcol" value="LINENM" /> 작업장</label><br />
                        <label><input type="checkbox" class="chk-printcol" value="ITEMID" /> 품목ID</label><br />
                        <label><input type="checkbox" class="chk-printcol" value="ITEMCD" /> 품목코드</label><br />
                        <label><input type="checkbox" class="chk-printcol" value="ITEMNM" /> 품명</label><br />
                        <label><input type="checkbox" class="chk-printcol" value="ITEMSPEC" /> 규격</label><br />
                        <label><input type="checkbox" class="chk-printcol" value="PRCNM" /> 공정</label><br />
                        <label><input type="checkbox" class="chk-printcol" value="EQMNM" /> 라인</label><br />
                        <label><input type="checkbox" class="chk-printcol" value="CT" /> CT</label><br />
                        <label><input type="checkbox" class="chk-printcol" value="EFFI" /> 효율</label><br />
                        <label><input type="checkbox" class="chk-printcol" value="UPH" /> UPH</label><br />
                        <label><input type="checkbox" class="chk-printcol" value="ONESQTY" /> 1S수량</label><br />
                        <label><input type="checkbox" class="chk-printcol" value="PLANQTY" /> 월생산계획수량</label><br />
                        <label><input type="checkbox" class="chk-printcol" value="GOODQTY" /> 월생산수량</label><br />
                        <label><input type="checkbox" class="chk-printcol" value="ADDSALQTY" /> 추가수주량</label><br />
                        <label><input type="checkbox" class="chk-printcol" value="ADDPLANQTY" /> 추가생산계획량</label><br />
                        <label><input type="checkbox" class="chk-printcol" value="LEFTPLANQTY" /> 월계획잔량</label><br />
                        <label><input type="checkbox" checked="checked" disabled="disabled" /> 주간합계·일자 (고정)</label>
                    </div>
                    <div style="margin-top:12px;">
                        <Its:button runat="server" Label="인쇄" ID="btn_PRINT_GO" BackColor="CustomButton2" Width="150" />
                    </div>
                    <div style="margin-top:6px;">
                        <Its:button runat="server" Label="닫기" ID="btn_PRINT_CLOSE" BackColor="CustomButton3" Width="150" />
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
