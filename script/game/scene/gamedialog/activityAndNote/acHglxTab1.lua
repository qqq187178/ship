function acHglxDialog:showTab1(cell)
    local vo=acHglxVoApi:getAcVo()
    local cfg=vo.acCfg
    self:initBigMap(cell)

    local uiVersion = acHglxVoApi:getUiVersion()

    local bgpic,bgRect = "BlackAlphaBg.png", CCRect(10, 10, 1, 1)
    local opacity1,opacity2 = 200,255
    local posY1,posY2 = self.tvH,0
    if uiVersion == 2 then
        bgpic,bgRect = "newYear_bar3.png", CCRect(22, 18, 2, 1)
        opacity1,opacity2 = 255,255
        posY1,posY2 = self.tvH - 2,5
    end
    if uiVersion == 3 then
        bgpic,bgRect = "ac_hglx_mapDi.png", CCRect(0, 0, 0, 0)
        opacity1,opacity2 = 255,255
        posY1,posY2 = self.tvH - 200,5
    end
    -- G_addScale9Sp(cell, ccp(0,posY1), bgpic,bgRect, CCSizeMake(self.bkgW, 100), {anchorCcp=ccp(0,1), opacity=opacity1, touchNum=4, layerNum=self.layerNum})
    G_addScale9Sp(cell, ccp(0,posY2), bgpic,bgRect, CCSizeMake(self.bkgW, 100), {anchorCcp=ccp(0,0), opacity=opacity2, touchNum=4, layerNum=self.layerNum})

    local sx=20
    local sy=self.tvH-240
    for i=1,4 do
        local itemTb={{hglx_a1=vo.a1}, {hglx_a2=vo.a2}, {hglx_a3=vo.a3}, {hglx_a4=vo.a4}}
        local item=FormatItem({hglx=itemTb[i]})[1]

        G_addItem(cell, self.layerNum, ccp(sx+130*(i-1), sy), 40, item, {anchorCcp=ccp(0,0.5), touchNum=5,childNum=5})
        G_addLb(cell, ccp(sx+55+130*(i-1), sy), "x"..vo["a"..i], 20, {anchorCcp=ccp(0,0.5),childNum=5})
    end
    local timeColor
    if uiVersion == 2 then
        timeColor = ccc3(244,135,57)
    elseif uiVersion == 3 then
        timeColor = G_ColorWhite
    end
    G_addAcTime(cell, vo.st, vo.et-24*3600, ccp(G_SW/2,sy+90), {type=1, anchorCcp=ccp(0.5,1),fColor=timeColor,childNum=5})
    if uiVersion == 2 then
        G_addInfoBtn(cell, self.layerNum, ccp(self.bkgW-35,sy+65), 7, "ac_hglx_tab1_info",{touchNum=5, scale=1, anchorCcp=ccp(1,1),paramTb={{},{},{},{cfg.passHp*100}},btnPic="yellow_info_btn.png",btnPicDown="yellow_info_btnDown.png"})
    elseif uiVersion == 3 then
        G_addInfoBtn(cell, self.layerNum, ccp(self.bkgW-35,sy+85), 7, "ac_hglx_tab1_info",{touchNum=5, anchorCcp=ccp(1,1),paramTb={{},{},{},{cfg.passHp*100}}})
    else
        G_addInfoBtn(cell, self.layerNum, ccp(self.bkgW-35,sy+65), 7, "ac_hglx_tab1_info",{touchNum=5, anchorCcp=ccp(1,1),paramTb={{},{},{},{cfg.passHp*100}}})
    end
    local centerSp=G_addSp(cell, ccp(self.bkgW*0.5,sy-30), "ac_hglx_btd.png", {anchorCcp=ccp(0.5,1),noTouch=true})
    G_addLb(centerSp, ccp(centerSp:getContentSize().width*0.5, centerSp:getContentSize().height*0.5), getlocal("ac_hglx_lb6",{#cfg.mapList-self.hasChapter-1,#cfg.mapList-1}), G_getLS(22,18), {anchorCcp=ccp(0.5,0.5)})

    sy=45
    for i=1,3 do
       G_addSp(cell, ccp(sx+100*(i-1), sy), self:getMapPic(999,i), {anchorCcp=ccp(0,0.5), scale=1,childNum=5})
       G_addLb(cell, ccp(sx+50+100*(i-1), sy), self["hasNum"..i], 22, {anchorCcp=ccp(0,0.5),childNum=5})
    end

    local function refreshFun()
        self:update()
    end

    local function fightHandler(tag)
        local td = acHglxSetTankDialog:new(refreshFun)
        local vd = td:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("serverWarLocal_outbound"),true,self.layerNum+1)
        sceneGame:addChild(vd,self.layerNum)
    end
    
    local btnPic,btnPicDown = "BtnOkSmall.png","BtnOkSmall_Down.png"
    local btnScale = 1
    local btnX,btnY = self.bkgW-10,sy
    local itemLbColor
    if uiVersion == 2 then
        btnPic,btnPicDown = "newYear_btn_yellow.png","newYear_btnDown_yellow.png"
        btnScale = 1
        btnX = btnX + 20
        itemLbColor = ccc3(112,55,55)
    end
    local btnItem = G_addBtn(cell, self.layerNum, ccp(btnX,btnY), getlocal("ac_hglx_lb3"), "newUI_btn4.png","newUI_btn4.png", fightHandler, {touchNum=5, anchorCcp=ccp(1,0.5), scale=btnScale,ftag = 11})
    if itemLbColor then
        local itemLb = tolua.cast(btnItem:getChildByTag(11),"CCLabelTTF")
        if itemLb then
            itemLb:setColor(itemLbColor)
        end
    end
    local function showRank()
        if playerVoApi:getPlayerAid()==0 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_hglx_lb13"),30)
            do return end
        end
        local dialog=acHglxRankDialog:new()
        dialog:show(self.bgLayer,self.layerNum+3)
    end
    btnX = self.bkgW-165
    if uiVersion == 2 then
        btnPic,btnPicDown = "newYear_btn_blue.png","newYear_btnDown_blue.png"
    end
    G_addBtn(cell, self.layerNum, ccp(btnX,btnY), getlocal("ac_hglx_lb5"), "newUI_btn6.png","newUI_btn6.png", showRank, {touchNum=5, anchorCcp=ccp(1,0.5), scale=btnScale})

end
