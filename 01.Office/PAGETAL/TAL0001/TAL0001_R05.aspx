<%-- TAL0001_R05: 설비 일상점검 등록 (태블릿) --%>
<%@ Page Title="" Language="C#" MasterPageFile="~/Common/Kiosk/Kiosk.master" AutoEventWireup="true"
    CodeFile="TAL0001_R05.aspx.cs" Inherits="TAL0001_R05" %>


<%-- HEAD --%>
<asp:Content ContentPlaceHolderID="CPH_HEAD" Runat="Server" >
    <script type="text/javascript" src="TAL0001_R05.js?ver=<%= BasePage.srcVersion %>"></script>
    <link rel="stylesheet" href="TAL0001_R05.css?ver=<%= BasePage.srcVersion %>" />

</asp:Content>

<%-- SEARCH PANEL --%>
<asp:Content ContentPlaceHolderID="CPH_SEARCH" runat="Server">

</asp:Content>

<%-- BODY --%>
<asp:Content ContentPlaceHolderID="CPH_BODY" runat="Server">
    <Its:div runat="server" Type="SplitTop">
        <Its:combo runat="server" Label="작업장" ID="cmb_LINECD" REF01="07" GPCD="*LINECD" MarginLeft="10" MarginTop="10" InputWidth="160" />
        <Its:combo runat="server" Label="공정" ID="cmb_EQMTP" GPCD="*EQMTP" MarginLeft="20" MarginTop="10" InputWidth="120" />
        <Its:combo runat="server" Label="라인" ID="cmb_EQMGROUP1" GPCD="*EQMGROUP1" MarginLeft="20" MarginTop="10" InputWidth="120" />
    <div id="EQM_LIST"
         style="width:100%;
         height:160px;
         overflow:auto;
         padding:0px;">
    </div>

    </Its:div>
    <Its:split runat="server" Type="Horizon" />
    <Its:div runat="server" Type="SplitDown">
        <Its:div runat="server" Type="SplitTop" ID="div1">
            <Its:dateRange runat="server" Label="조회일자" FieldFrom="SDATE" FieldTo="EDATE" ID="date_RANGEDATE" MarginTop="15"/>
            <Its:find runat="server" Label="작업자" Field="EMPCD" ID="find_EMPCD" REF01="44F20" GPCD="EMPCD" InputWidth="100"  NameWidth="100" MarginTop="15"/>
             <Its:newline runat="server" Resizeable="false" />
             <Its:button runat="server" Label="조    회" ID="btn_SEARCH" BackColor="CommonButton" MarginTop="10" MarginLeft="20" MarginBottom="10" Width="150" Height="50"   />
             <Its:button runat="server" Label="점    검" ID="btn_REG"  BackColor="CustomButton" MarginTop="10" MarginLeft="20" MarginBottom="10" Width="150" Height="50"/>
             <Its:button runat="server" Label="수    정" ID="btn_EDIT" BackColor="GrayDark1" MarginTop="10"  MarginLeft="20" MarginBottom="10" Width="150" Height="50"/>
             <Its:button runat="server" Label="삭    제" ID="btn_DELETE" BackColor="CustomButton3" MarginTop="10" MarginLeft="20" MarginBottom="10" Width="150" Height="50"/>
             <Its:button runat="server" Label="문제점/조치사항" ID="btn_REMARK" MarginTop="10" MarginLeft="20" MarginBottom="10" Width="200"  Height="50"/>
        </Its:div>
      <Its:split runat="server" Type="Horizon" Resizeable="false" />
        <Its:div runat="server" Type="SplitDown">
            <Its:div runat="server" Type="SplitLeft"  LeftWidthPc="18"  >
                <Its:grid runat="server" ID="grid1"   />
           </Its:div>
           <Its:split runat="server" Type="Vertical" />

           <Its:div runat="server" Type="SplitRight" >
                <Its:grid runat="server" ID="grid2" />
           </Its:div>

        </Its:div>
    </Its:div>

</asp:Content>



<%-- POP --%>
<asp:Content ContentPlaceHolderID="CPH_POP" runat="server">
    <%-- 2026-12-10 높이 500 → 600 (점검항목 그리드 줄 수 늘림, 화면을 꽉 채우면 끌어 옮길 공간이 없어 600 으로 둠), 위쪽 입력칸 3칸 3줄 정렬 (pop-row/pop-cell 은 TAL0001_R05.css) --%>
    <Its:pop runat="server" ID="pop1" Title="일상점검 등록" Type="add" Width="1200" Height="600">
        <Its:div runat="server" Type="SplitTop" ID="pdiv1">
            <div class="pop-row">
                <div class="pop-cell">
                    <Its:date runat="server" Label="점검일자" ID="pop1_date_BASEDATE" Field="BASEDATE" LabelWidth="80" />
                </div>
                <div class="pop-cell">
                    <Its:date runat="server" Label="등록일시" ID="pop1_txt_REGDATE" Field="DATE" LabelWidth="80" />
                    <Its:text runat="server" Label="등록시간" ID="pop1_txt_BASETIME"  Field="BASETIME" InputWidth="5" Type="hhmm" HiddenLabel="true"   />
                </div>
                <div class="pop-cell">
                    <Its:find runat="server" Label="점검자" ID="pop1_find_EMPCD" Field="EMPCD" REF01="44F20" GPCD="EMPCD" LabelWidth="80" InputWidth="90" NameWidth="116" />
                </div>
            </div>
            <%-- 2026-12-07 점검라인·생산품목 (설비가 매칭된 생산라인, 그 라인에 지금 선택된 생산품). 표시만 --%>
            <div class="pop-row">
                <div class="pop-cell">
                    <Its:text runat="server" Label="점검라인" ID="pop1_txt_LINENM" ReadOnly="true" LabelWidth="80" InputWidth="240" />
                </div>
                <div class="pop-cell">
                    <Its:text runat="server" Label="생산품목" ID="pop1_txt_ITEMCD" ReadOnly="true" LabelWidth="80" InputWidth="240" />
                </div>
                <div class="pop-cell">
                    <Its:text runat="server" Label="리비전" ID="pop1_txt_REVTEXT" Field="REVTEXT" ReadOnly="true" LabelWidth="80" InputWidth="60" />   <%-- 2026-11-26 일상점검 계획 리비전번호 --%>
                    <%-- 2026-12-07 위치사진 보기 (설비 최신 승인 REV 의 사진) --%>
                    <Its:button runat="server" Label="위치사진" ID="pop1_btn_IMG" BackColor="CustomButton2" MarginLeft="20" Width="120" />
                </div>
            </div>
            <%-- 2026-12-10 생산품명은 품목코드·규격보다 길어서 두 칸 폭 --%>
            <div class="pop-row">
                <div class="pop-cell pop-cell-2">
                    <Its:text runat="server" Label="생산품명" ID="pop1_txt_ITEMNM" ReadOnly="true" LabelWidth="80" InputWidth="640" />
                </div>
                <div class="pop-cell">
                    <Its:text runat="server" Label="생산규격" ID="pop1_txt_ITEMSPEC" ReadOnly="true" LabelWidth="80" InputWidth="240" />
                </div>
            </div>
        </Its:div>

        <Its:split runat="server" Type="Horizon" Resizeable="false"/>

        <Its:div runat="server" Type="SplitDown"  >

            <Its:grid runat="server" ID="grid3"/>
        </Its:div>
    </Its:pop>

    <%-- 2026-12-10 등록 팝업과 같은 높이·칸 정렬 --%>
    <Its:pop runat="server" ID="pop2" Title="일상점검 수정" Type="add" Width="1200" Height="600">
        <Its:div runat="server" Type="SplitTop" ID="pdiv2">
            <div class="pop-row">
                <div class="pop-cell">
                    <Its:date runat="server" Label="점검일자" ID="pop2_date_BASEDATE" Field="BASEDATE" LabelWidth="80" />
                </div>
                <div class="pop-cell">
                    <Its:date runat="server" Label="등록일시" ID="pop2_date_REGDATE" Field="DATE" LabelWidth="80" />
                    <Its:text runat="server" Label="등록시간" ID="pop2_txt_BASETIME"  Field="BASETIME" InputWidth="5" Type="hhmm" HiddenLabel="true"   />
                </div>
                <div class="pop-cell">
                    <Its:find runat="server" Label="점검자" ID="pop2_find_EMPCD" Field="EMPCD" REF01="44F20" GPCD="EMPCD" LabelWidth="80" InputWidth="90" NameWidth="116" />
                </div>
            </div>
            <div class="pop-row">
                <div class="pop-cell">
                    <Its:text runat="server" Label="리비전" ID="pop2_txt_REVTEXT" Field="REVTEXT" ReadOnly="true" LabelWidth="80" InputWidth="240" />   <%-- 2026-11-26 그 점검에 쓴 계획 리비전번호 --%>
                </div>
            </div>
        </Its:div>

       <Its:split runat="server" Type="Horizon" Resizeable="false"/>

        <Its:div runat="server" Type="SplitDown"  >

            <Its:grid runat="server" ID="grid4"/>
        </Its:div>
    </Its:pop>

    <%--------------------------------점검값 팝업 (등록·수정 공용)--------------------------------------------------------------------------------------------------------%>
    <Its:pop runat="server" ID="pop_NUM" Title="점검값등록" Width="390"   >
        <Its:div runat="server" Type="SplitTop" ID="pdiv_GOODQTY" BackColor="White">
            <Its:num runat="server" Label="점검값" ReadOnly="true" ID="txt_GOODQTY_TAL0001_R05" MarginTop="70" LabelWidth="110" InputWidth="220" />
        </Its:div>

        <Its:split runat="server" Type="Horizon" Resizeable="false"/>

        <Its:div runat="server" Type="SplitDown">

            <Its:button runat="server" Label="7" Width="90" Height="80" ID="btn_7_TAL0001_R05" BackColor="Black"/>
            <Its:button runat="server" Label="8" Width="90" Height="80" ID="btn_8_TAL0001_R05" BackColor="Black"  />
            <Its:button runat="server" Label="9" Width="90" Height="80" ID="btn_9_TAL0001_R05" BackColor="Black"/>
            <Its:button runat="server" Label="◀" Width="90" Height="80" ID="btn_DEL_TAL0001_R05" BackColor="Black"/>
            <Its:newline runat="server" />

            <Its:button runat="server" Label="4" Width="90" Height="80" ID="btn_4_TAL0001_R05" BackColor="Black"/>
            <Its:button runat="server" Label="5" Width="90" Height="80" ID="btn_5_TAL0001_R05" BackColor="Black"/>
            <Its:button runat="server" Label="6" Width="90" Height="80" ID="btn_6_TAL0001_R05" BackColor="Black"/>
            <Its:button runat="server" Label="C" Width="90" Height="80" ID="btn_CLEAR_TAL0001_R05" ForeColor="White"/>
            <Its:newline runat="server" />

            <Its:button runat="server" Label="1" Width="90" Height="80" ID="btn_1_TAL0001_R05" BackColor="Black"/>
            <Its:button runat="server" Label="2" Width="90" Height="80" ID="btn_2_TAL0001_R05" BackColor="Black"/>
            <Its:button runat="server" Label="3" Width="90" Height="80" ID="btn_3_TAL0001_R05" BackColor="Black"/>
            <Its:button runat="server" Label="." Width="90" Height="80" ID="btn_DOT_TAL0001_R05" BackColor="Black"/>
            <Its:newline runat="server" />

            <Its:button runat="server" Label="0" Width="186" Height="80" ID="btn_0_TAL0001_R05" BackColor="Black"/>
            <Its:button runat="server" Label="등록" Width="186" Height="80" ID="btn_ADDRST_TAL0001_R05" BackColor="CustomButton"/>
        </Its:div>
    </Its:pop>


    <Its:pop runat="server" ID="pop_OK" Title="OK/NG 등록" Width="180">
       <Its:button runat="server" Label="OK" Width="141" Height="95" ID="btn_OK_TAL0001_R05" BackColor="CustomButton"/>
       <Its:button runat="server" Label="NG" Width="141" Height="95" ID="btn_NG_TAL0001_R05" BackColor="CustomButton3"  />
    </Its:pop>


    <%-- 2026-12-07 점검항목 위치사진 보기 (PRD6001_R02 에서 리비전당 1장 등록) --%>
    <Its:pop runat="server" ID="pop_IMGVIEW" Title="점검항목 위치사진" Width="1100" Height="680">
        <div id="pop_IMGVIEW_BOX"></div>
    </Its:pop>

    <Its:pop runat="server" ID="pop_PROB_SOL"  Type="add" Title="문제점/조치사항" Width="1250" >
       <Its:textarea runat="server" Label="문제점" ID="txtArea_PROBLEM" Field="PROBLEM" InputWidth="500" InputHeight="180"  />

        <Its:textarea runat="server" Label="조치사항" ID="txtArea_SOLUTION" Field="SOLUTION" InputWidth="500" InputHeight="180" />
    </Its:pop>
</asp:Content>
