acHglxChapter1Dialog=commonDialog:new()

function acHglxChapter1Dialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function acHglxChapter1Dialog:showDialog(layerNum, chapterId, refreshFun, rank)
    local vo=acHglxVoApi:getAcVo()
    self.rank=rank
    self.chapterId=chapterId
    self.refreshFun=refreshFun
    local function callFun()
        self.isToday=acHglxVoApi:isToday()

        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/taskTab3Img.plist")
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acCpem.plist")

        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/newTopImages.plist")
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acup.plist")
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/allianceDomain/allianceDomainImage.plist")
        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

        -- G_closeAllCommonDialog()
        local openDialog=acHglxChapter1Dialog:new()
        local vd = openDialog:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,"",true,layerNum+1);
        sceneGame:addChild(vd,layerNum+1)
    end

    -- if vo.xxx==nil then
    --     G_getActiveList(callFun)
    -- else 
        callFun()
    -- end
end

function acHglxChapter1Dialog:initTableView()
    local function touchFun()
        self:close()
    end
    local maskBkg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),touchFun)
    maskBkg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    maskBkg:setAnchorPoint(ccp(0,0))
    maskBkg:setOpacity(200)
    self.bgLayer:addChild(maskBkg)
    maskBkg:setTouchPriority(-(self.layerNum-1)*20-3)
    maskBkg:setIsSallow(true)
    self.maskBkg=maskBkg

    local vo=acHglxVoApi:getAcVo()
    local cfg=vo.acCfg.mapList[self.chapterId]
    if self.chapterId==vo.acCfg.superChapter.chapterId then
        cfg=vo.acCfg.superChapter
    end
    local ctype=cfg.isboss and cfg.isboss+1 or 1
    self.bkgW=600
    self.bkgH=850

    local uiVersion = acHglxVoApi:getUiVersion()

    local bkg
    if uiVersion == 2 then
        bkg=LuaCCScale9Sprite:createWithSpriteFrameName("newYear_panel.png",CCRect(304, 80,2,1),function () end)
    elseif uiVersion == 3 then
        bkg=LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png", CCRect(268, 50, 1, 1),function()end)
    else
        bkg = LuaCCScale9Sprite:createWithSpriteFrameName("acAnniversary3_big_bg.png",CCRect(304, 80, 1, 1),function()end)
    end
    bkg:setContentSize(CCSizeMake(self.bkgW,self.bkgH))
    bkg:setAnchorPoint(ccp(0.5,0.5))
    bkg:setPosition(ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight*0.5))
    self.bgLayer:addChild(bkg)
    self.bkg=bkg

    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end
    self.bgLayer:setOpacity(0)
    self.closeBtn:setOpacity(0)
    self.titleLabel:setString("")

    local tlb = GetTTFLabel(getlocal("ac_hglx_boss_name"..ctype),G_getLS(G_mainTitleSize,20))
    tlb:setAnchorPoint(ccp(0.5,1))
    tlb:setPosition(ccp(self.bkgW*0.5,self.bkgH-8))
    self.bkg:addChild(tlb)
    if uiVersion == 2 then
        tlb:setColor(G_orangeBtnColor)
    end

    local function cfun()
        self:close()
    end
    local cBtnItem
    local cBtnX,cBtnY
    if uiVersion == 2 then
        cBtnItem = GetButtonItem6("newYear_close.png",cfun)
        cBtnX,cBtnY = self.bkgW-15,self.bkgH-9
    elseif uiVersion == 3 then
        cBtnItem = GetButtonItem6("newUI_closeBtn.png",cfun)
        cBtnX,cBtnY = self.bkgW-15,self.bkgH-9
    else
        cBtnItem=GetButtonItem("acAnniversary3_exit1.png","acAnniversary3_exit2.png","acAnniversary3_exit2.png",cfun)
        cBtnX,cBtnY = self.bkgW-35,self.bkgH-5
    end
    cBtnItem:setAnchorPoint(ccp(1,1))
    local cBtn = CCMenu:createWithItem(cBtnItem)
    cBtn:setPosition(cBtnX,cBtnY)
    cBtn:setTouchPriority(-(self.layerNum-1)*20-26)
    bkg:addChild(cBtn,2)

    local bossSp=G_addSp_noPlist(self.bkg, "public/achglx/achglx_bossImg"..ctype..".jpg", ccp(self.bkgW*0.5, self.bkgH-50), {anchorCcp=ccp(0.5,1)})
    local bossW=bossSp:getContentSize().width
    local bossH=bossSp:getContentSize().height

    G_addPro(bossSp, ccp(30, bossH-50), "ac_hglx_pro.png", "ac_hglx_proBkg.png", vo.level[self.chapterId], 1, {proStr=getlocal("ac_ghost_lb3",{vo.level[self.chapterId]*100})})

    if cfg.matchBomb then
        local lb=G_addLb(bossSp, ccp(30,bossH-80), getlocal("ac_hglx_lb7"), 22, {anchorCcp=ccp(0,0.5)})
        local bulletPic = "ac_hglx_bullet"..cfg.matchBomb..".png"
        if uiVersion == 2 or uiVersion == 3 then
            bulletPic = "ac_hglx_bullet"..cfg.matchBomb.."_2.png"
        end
        G_addSp(bossSp, ccp(35+lb:getContentSize().width,bossH-80), bulletPic, {anchorCcp=ccp(0,0.5), scale=1})
    else
        G_addLb(bossSp, ccp(30,bossH-80), getlocal("ac_hglx_lb8"), 22, {anchorCcp=ccp(0,0.5)})
    end

    G_addSp(bkg,ccp(3,15),"ac_hglx_windowBg.png",{anchorCcp=ccp(0,0),childNum=0,noTouch=true,scale=1.14})
    G_addSp(bkg,ccp(300,260),"newUI_titleBkg3.png",{anchorCcp=ccp(0.5,1)})
    G_addLb(bkg,ccp(300,260),getlocal("ac_ryml_tab1"),G_getLS(20,16),{anchorCcp=ccp(0.5,1)})

    if cfg.isboss==2 then
        self:initUi(bossSp, bossW)
    else
        self:initUi2(self.bkg, bossW, vo)
    end

    local function goFight()
        local function callFun()
            self:refreshFun()
            self:close()
        end
        local function fightFun()
            acHglxVoApi:goFight(self.chapterId,callFun)
        end

        local zType=cfg.matchBomb and cfg.matchBomb or 0
        if vo.a1<1 and vo.a2<1 and vo.a3<1 and vo.a4<1 and (cfg.isboss and true or cfg.isboss~=2) and self.chapterId~=vo.acCfg.superChapter.chapterId then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_hglx_lb31"),30)
        elseif zType>0 and vo["a"..zType]<1 and vo.a4<1 then
            local function fightFun2()
                fightFun()
            end
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),fightFun2,getlocal("dialog_title_prompt"),getlocal("ac_hglx_lb26"),nil,self.layerNum+2,nil,nil,nil,getlocal("confirm"),getlocal("cancel"))
        else
            fightFun()
        end
    end

    local function drawFun(tag)
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.hglx then
                acHglxVoApi:updateData(sData.data.hglx)
                FormatItem2(sData.data.hglx.reward, true, true)
                if self.drawBtn then
                    self.drawBtn:setEnabled(false)
                end
            end
        end
        if tag==1 then
            G_dadian2("ac_hglx_draw_boss1", 1)
            socketHelper:hglx_rankreward(4, realSwitchSubTab)
        else
            G_dadian2("ac_hglx_draw_boss2", 1)
            socketHelper:hglx_bossreward(tag, realSwitchSubTab)
        end
    end
    
    if vo.level[self.chapterId]<=0 then
        local bossDrawType=0
        local isDraw=false
        if cfg.isboss==1 then
            for k,v in pairs(vo.acCfg.littleBoss) do
                if v==self.chapterId then
                    if vo.lb[k][1]==1 then
                        bossDrawType=self.chapterId
                        isDraw=vo.lb[k][2]==0
                    end
                end
            end
        end
        if cfg.isboss==2 then
            bossDrawType=1
            isDraw=vo.bb[2]==0

            G_addWrapLb(bkg, ccp(self.bkgW*0.5, 135), getlocal("ac_hglx_lb36"), 20, 550, {anchorCcp=ccp(0.5,0.5), lbType="center"})
        end
        if bossDrawType>0 then
            if isDraw==false then
                local drawBtn=G_addBtn(bkg, self.layerNum, ccp(self.bkgW*0.5, 20), getlocal("ac_anniversary2_btn_got"), "ac_common_btn3.png", "ac_common_btn4.png", drawFun, {touchNum=26, anchorCcp=ccp(0.5,0), tag=bossDrawType})
                drawBtn:setEnabled(false)
            else
                self.drawBtn=G_addBtn(bkg, self.layerNum, ccp(self.bkgW*0.5, 20), getlocal("ac_anniversary2_btn_get"), "ac_common_btn3.png", "ac_common_btn4.png", drawFun, {touchNum=26, anchorCcp=ccp(0.5,0), tag=bossDrawType})
            end
        end
    else
        G_addBtn(bkg, self.layerNum, ccp(self.bkgW*0.5, 30), getlocal("tankAtk"), "newUI_btn4.png", "newUI_btn4.png", goFight, {touchNum=26, anchorCcp=ccp(0.5,0), tag=1})
    end

    return self.bgLayer
end

function acHglxChapter1Dialog:initUi(bossSp, bossW)
    for i=1,3 do
        local rH=44
        local rbkg = G_addScale9Sp(bossSp, ccp(0, 20+(rH+5)*(3-i)), "ac_hglx_img4.png", CCRect(124,22,1,1), CCSizeMake(300, rH), {anchorCcp=ccp(0,0)} )
        G_addSp(rbkg, ccp(0,rH*0.5), "top"..i..".png", {anchorCcp=ccp(0,0.5), scale=0.8})
        
        local xxTb={"~","~"}
        local str1=getlocal("ac_hglx_lb22")
        local str2=getlocal("ac_hglx_lb22")
        if self.rank[i] then
            local str=self.rank[i][3]
            local a,six=string.find(str, "^", 1, true)

            xxTb[1]=string.sub(str, 1, six-1)
            xxTb[2]=string.sub(str, six+1)

            str1=xxTb[1].." "..self.rank[i][1]
            str2=getlocal("ac_hglx_lb10",{xxTb[2]})
        end
        
        G_addLb(rbkg, ccp(65,rH), str1 , 20, {anchorCcp=ccp(0,1), fColor=G_ColorYellowPro})
        G_addLb(rbkg, ccp(65,0), str2, 20, {anchorCcp=ccp(0,0)})
    end
   
    local function showRank()
        local dialog=acHglxBossRankDialog:new()
        dialog:show(self.bgLayer,self.layerNum+1)
    end
    G_addBtn(bossSp, self.layerNum, ccp(bossW-20, 20), "", "ac_hglx_rank.png", "ac_hglx_rank.png", showRank, {touchNum=26, anchorCcp=ccp(1,0), tag=1})
end

function acHglxChapter1Dialog:initUi2(cell, bossW, vo)
    local cfg=vo.acCfg.mapList[self.chapterId]
    local rewardTb=vo.acCfg.sp1
    local lbStr=getlocal("ac_hglx_lb19")
    if cfg and cfg.isboss==1 and vo.level[self.chapterId]<=0 then
        lbStr=getlocal("ac_hglx_lb32")
        rewardTb=vo.acCfg.lBossExtra
    end

    -- local titleSp=G_addSp(cell, ccp(bossW*0.5,260), "ac_hglx_img6.png", {anchorCcp=ccp(0.5,1)})
    G_addLb(cell, ccp(300, 200), lbStr, 20, {anchorCcp=ccp(0.5,0.5),fColor=ccc3(101,227,254)})

    local rd=FormatItem(rewardTb, true, true)
    local itemW1=70
    local midW1=2
    local len1=#rd
    local sx=G_getCenterSx(self.bkgW, itemW1, len1, midW1)

    local cb1 = function(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return 1
        elseif fn=="tableCellSizeForIndex" then
            local tmpSize=CCSizeMake(#rd * 75,75)
            return tmpSize
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()
            local firstPosX = 37.5
            for k,v in pairs(rd) do
                local icon = G_getItemIcon(v,65,true,self.layerNum+1,nil,nil,nil,nil,nil,true,65)
                icon:setPosition(ccp(firstPosX+75*(k-1),65*0.5))
                icon:setTouchPriority(-(self.layerNum-1)*20-3)
                cell:addChild(icon)
            end
            return cell
        elseif fn=="ccTouchBegan" then
            self.isMoved=false
            return true
        elseif fn=="ccTouchMoved" then
            self.isMoved=true
        elseif fn=="ccTouchEnded"  then
           
        end
    end
    local hd1 = LuaEventHandler:createHandler(cb1)
    self.rewardList1 = LuaCCTableView:createHorizontalWithEventHandler(hd1,CCSizeMake(500,80),nil)
    self.rewardList1:setAnchorPoint(ccp(0,0.5))
    self.rewardList1:setPosition(50,110)
    self.rewardList1:setTableViewTouchPriority(-(self.layerNum-1)*20-8)
    cell:addChild(self.rewardList1,5)
    -- for i=1,len1 do
    --     G_addItem(cell,self.layerNum,ccp(sx+(i-1)*(itemW1+midW1),100),itemW1,rd[i],{anchorCcp=ccp(0.5,0),isShowNum=true,touchNum=8})
    --     -- local heroIcon = G_getItemIcon(rd[i],itemW1,true,self.layerNum+1)
    --     -- heroIcon:setTouchPriority(-(self.layerNum-1)*20-28)
    --     -- heroIcon:setAnchorPoint(ccp(0.5,0))
    --     -- heroIcon:setPosition(sx+(i-1)*(itemW1+midW1),120)
    --     -- cell:addChild(heroIcon)

    --     -- local numLb=GetTTFLabel("x"..rd[i].num,G_getLS(25,22))
    --     -- numLb:setAnchorPoint(ccp(0.5,1))
    --     -- numLb:setPosition(heroIcon:getPositionX(),heroIcon:getPositionY()-5)
    --     -- cell:addChild(numLb)
    -- end

end

function acHglxChapter1Dialog:updateUI()

end


function acHglxChapter1Dialog:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self=nil
end




