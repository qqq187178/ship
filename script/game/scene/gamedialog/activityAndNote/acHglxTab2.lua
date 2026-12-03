function acHglxDialog:showTab2(cell)
    local vo=acHglxVoApi:getAcVo()
    local cfg=vo.acCfg
    local uiVersion = acHglxVoApi:getUiVersion()
    local sx=20
    if uiVersion == 2 then
        sx=25
        G_addScale9Sp(cell, ccp(5,self.tvH-2), "newYear_bar3.png", CCRect(22, 18, 2, 1), CCSizeMake(self.bkgW-10, 100), {anchorCcp=ccp(0,1), opacity=255, touchNum=4, layerNum=self.layerNum})
    end
    
    local sy=self.tvH-240
    for i=1,4 do
        local itemTb={{hglx_a1=vo.a1}, {hglx_a2=vo.a2}, {hglx_a3=vo.a3}, {hglx_a4=vo.a4}}
        local item=FormatItem({hglx=itemTb[i]})[1]

        G_addItem(cell, self.layerNum, ccp(sx+130*(i-1), sy), 40, item, {anchorCcp=ccp(0,0.5), touchNum=5})
        G_addLb(cell, ccp(sx+55+130*(i-1), sy), "x"..vo["a"..i], 20, {anchorCcp=ccp(0,0.5)})
    end
    local timeColor
    if uiVersion == 2 then
        timeColor = ccc3(244,135,57)
    elseif uiVersion == 3 then
        timeColor = G_ColorWhite
    end
    G_addAcTime(cell, vo.st, vo.et-24*3600, ccp(G_SW/2,sy+90), {type=1, anchorCcp=ccp(0.5,1),fColor=timeColor,childNum=5})
    if uiVersion == 2 then
        G_addInfoBtn(cell, self.layerNum, ccp(self.bkgW-35,sy+65), 1, "ac_hglx_tab2_info",{touchNum=5, scale=1, anchorCcp=ccp(1,1),btnPic="yellow_info_btn.png",btnPicDown="yellow_info_btnDown.png"})
    elseif uiVersion == 3 then
        G_addInfoBtn(cell, self.layerNum, ccp(self.bkgW-35,sy+85), 7, "ac_hglx_tab1_info",{touchNum=5, anchorCcp=ccp(1,1),paramTb={{},{},{},{cfg.passHp*100}}})
    else
        G_addInfoBtn(cell, self.layerNum, ccp(self.bkgW-35,sy+65), 1, "ac_hglx_tab2_info",{touchNum=5, scale=0.8, anchorCcp=ccp(1,1)})
    end
    -- G_addLb(cell, ccp(self.bkgW*0.5, self.tvH-120), getlocal("ac_hglx_lb18"), G_getLS(22,18), {anchorCcp=ccp(0.5,0.5), fColor=ccc3(227,139,105)})

    local vo=acHglxVoApi:getAcVo()
    self.tvLen=#vo.acCfg.taskList
    local function callBack(...)
      return self:tab2Tv(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    local tv2=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bkgW,self.tvH-470),nil)
    tv2:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    tv2:setMaxDisToBottomOrTop(120)
    tv2:setAnchorPoint(ccp(0,0))
    tv2:setPosition(ccp(0,190))
    self.tv2=tv2
    cell:addChild(tv2)

    self:initOther(cell)
    G_addLb(cell, ccp(self.bkgW*0.5, 5), getlocal("ac_hdlz_lb3"), G_getLS(22,18), {anchorCcp=ccp(0.5,0), fColor=ccc3(227,139,105)})
end

function acHglxDialog:initOther(cell)
    local bkgW=630
    local bkgH=160
    local vo=acHglxVoApi:getAcVo()
    local cfg=vo.acCfg.taskList[self.tvLen]
    local uiVersion = acHglxVoApi:getUiVersion()
    local bkg
    if uiVersion == 2 then
        bkg=LuaCCScale9Sprite:createWithSpriteFrameName("newYear_bar3.png", CCRect(22, 18, 2, 1),function () end)
        bkg:setContentSize(CCSizeMake(bkgW,bkgH))
    elseif uiVersion == 3 then
        bkg = LuaCCSprite:createWithSpriteFrameName("ac_hglx_wqbj.png",function () end)
    else
        bkg=LuaCCScale9Sprite:createWithSpriteFrameName("ac_hglx_img1.png", CCRect(168, 50, 10, 10),function () end)
        bkg:setContentSize(CCSizeMake(bkgW,bkgH))
    end
    bkg:setAnchorPoint(ccp(0,0))
    bkg:setTouchPriority(-(self.layerNum-1)*20-5)
    bkg:setPosition(5,35)
    cell:addChild(bkg)

    local titleLb=GetTTFLabel(getlocal("ac_hglx_lb4",{vo.task[self.tvLen][2], cfg.limit[vo.curDay] or cfg.limit[#cfg.limit]}),22)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(bkgW*0.5,bkgH-15)
    bkg:addChild(titleLb,2)

    if uiVersion == 2 then
        local titleBg = LuaCCScale9Sprite:createWithSpriteFrameName("newYear_titleBg.png", CCRect(27, 14, 2, 2),function () end)
        titleBg:setContentSize(CCSizeMake(titleLb:getContentSize().width+60,math.max(titleLb:getContentSize().height+6,titleBg:getContentSize().height)))
        titleBg:setAnchorPoint(ccp(0.5,1))
        titleBg:setPosition(titleLb:getPositionX(),bkg:getContentSize().height)
        bkg:addChild(titleBg,1)
        titleLb:setPositionY(titleBg:getPositionY()-titleBg:getContentSize().height*0.5)
        titleLb:setColor(G_PropertyColor23)
    end
    if uiVersion == 3 then
        titleLb:setPosition(bkgW*0.5,bkgH-40)
    end

    local rd=FormatItem(cfg.r, true, true)
    for k,v in pairs(rd) do
        local icon,iconScale=G_getItemIcon(v,80,true,self.layerNum)
        icon:setTouchPriority(-(self.layerNum-1)*20-6)
        icon:setAnchorPoint(ccp(0,0))
        icon:setPosition(20+100*(k-1),15)
        bkg:addChild(icon)
        local numLb=GetTTFLabel("x"..FormatNumber(v.num),25/iconScale)
        numLb:setAnchorPoint(ccp(1,0))
        numLb:setTag(88)
        numLb:setPosition(icon:getContentSize().width-5,5)
        icon:addChild(numLb)
    end

    local function onClick2(tag,object)
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.hglx then
                acHglxVoApi:updateData(sData.data.hglx)
                G_dadian2("ac_hglx_task_0", self.buyNum)
                playerVoApi:setGems(playerVoApi:getGems()-cfg.num*self.buyNum)
                FormatItem2(sData.data.hglx.reward,true,true)
                self:update()
            end
        end
        -- local function gotoPayHandler()
        --     G_goToDialog("gb", self.layerNum + 1, true)
        -- end
        -- local function gotoBuy()
        --     socketHelper:hglx_task(cfg.index, realSwitchSubTab)
        -- end
        -- if playerVoApi:getGems()<cfg.num then 
        --     smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),gotoPayHandler,getlocal("dialog_title_prompt"),getlocal("alliance_createAllianceNoGem"),nil,self.layerNum+1,nil,nil,nil,getlocal("confirm"),getlocal("cancel"))
        -- else
        --     local smallD=smallDialog:new()
        --     smallD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),gotoBuy,getlocal("dialog_title_prompt"),getlocal("ac_jhxg_lb4",{cfg.num}),nil,self.layerNum+1)
        -- end

        local lastNum=(cfg.limit[vo.curDay] or cfg.limit[#cfg.limit])-vo.task[self.tvLen][2]
        local function sureFun(buyNum)
            self.buyNum=buyNum
            socketHelper:hglx_task(cfg.index, buyNum, realSwitchSubTab)
        end

        local td = acHglxBuyDialog:new()
        local canBuyNum=math.floor(playerVoApi:getGems()/cfg.num)
        local maxNum=math.min(canBuyNum,lastNum)
        td:init(self.layerNum+1,sureFun,1,maxNum,cfg.num,2)
    end
    local buyItem2
    if uiVersion == 2 then
        buyItem2 = GetButtonItem("newYear_btn_yellow.png","newYear_btnDown_yellow.png","newYear_btnDown_yellow.png",onClick2,1,getlocal("buy"),25,11)
        local itemLb = tolua.cast(buyItem2:getChildByTag(11),"CCLabelTTF")
        if itemLb then
            itemLb:setColor(ccc3(112,55,55))
        end
    elseif uiVersion == 3 then
        buyItem2 = GetButtonItem("newUI_btn4.png","newUI_btn4.png","newUI_btn4.png",onClick2,1,getlocal("buy"),25)
    else
        buyItem2 = GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall_Down.png",onClick2,1,getlocal("buy"),25)
        buyItem2:setScale(0.8)
    end
    local buyBtn2 = CCMenu:createWithItem(buyItem2)
    buyBtn2:setAnchorPoint(ccp(1,0))
    buyBtn2:setPosition(bkg:getContentSize().width-100,50)
    buyBtn2:setTouchPriority(-(self.layerNum-1)*20-6)
    bkg:addChild(buyBtn2)

    local goldIcon1 = CCSprite:createWithSpriteFrameName("IconGold.png")
    goldIcon1:setAnchorPoint(ccp(0,0.5))
    goldIcon1:setPosition(buyItem2:getContentSize().width/2+10,buyItem2:getContentSize().height+20)
    buyItem2:addChild(goldIcon1)

    local costLb1 = GetTTFLabel(cfg.num, 28)
    costLb1:setAnchorPoint(ccp(1,0.5))
    costLb1:setPosition(ccp(buyItem2:getContentSize().width/2,buyItem2:getContentSize().height+20))
    buyItem2:addChild(costLb1)
end

function acHglxDialog:tab2Tv(handler,fn,idx,cel)
    local uiVersion = acHglxVoApi:getUiVersion()
  if fn=="numberOfCellsInTableView" then
    return self.tvLen-1
  elseif fn=="tableCellSizeForIndex" then
    if uiVersion == 2 or uiVersion == 3 then
        return  CCSizeMake(self.bkgW,145)
    end
    return  CCSizeMake(self.bkgW,160)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local vo=acHglxVoApi:getAcVo()
    local cellH=160
    if uiVersion == 2 then
        cellH = 140
    end
    local cfg=vo.acCfg.taskList[idx+1]

    local info=vo.task[idx+1] or {}
    -- local iconStrTb={"icon_supply_lines.png","taskTab3_fb.png","taskTab3_zbts.png","taskTab3_cjzb.png","taskTab3_hbfz.png"}
    local curNum=tonumber(info[1] or 0)-tonumber(info[2] or 0)*cfg.num
    local maxNum=cfg.num
    local curDrawNum=info[2] or 0
    local maxDrawNum=cfg.limit[vo.curDay] or cfg.limit[#cfg.limit]

    local canDrawNum=math.min(math.floor(curNum/cfg.num), maxDrawNum-curDrawNum)

    local cellBkg
    if uiVersion == 2 then
        cellBkg = LuaCCSprite:createWithSpriteFrameName("ac_hglx_bar2.png",function () end)
    elseif uiVersion == 3 then
        cellBkg = LuaCCSprite:createWithSpriteFrameName("ac_hglx_cellBkg.png",function () end)
    else
        cellBkg = LuaCCScale9Sprite:createWithSpriteFrameName("ac_hglx_img2.png",CCRect(125, 16, 5, 5),function () end)
        cellBkg:setContentSize(CCSizeMake(self.bkgW-20, 145))
    end
    cellBkg:setAnchorPoint(ccp(0.5, 0))
    cellBkg:setPosition(self.bkgW*0.5,5)
    cell:addChild(cellBkg)

    local lbColor
    local posX = 10
    if uiVersion == 2 then
        lbColor = G_PropertyColor23
        posX = 20
    end

    local taskName=G_getTaskName(cfg.type, {FormatNumber(curNum), FormatNumber(maxNum)})
    local titleLb=GetTTFLabelWrap(taskName,G_getLS(22,16),CCSizeMake(450,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    titleLb:setPosition(posX,cellBkg:getContentSize().height-15)
    titleLb:setAnchorPoint(ccp(0,0.5))
    if lbColor then
        titleLb:setColor(lbColor)
    end
    cellBkg:addChild(titleLb)

    local function checkTvScroll()
        if self.tv2:getScrollEnable()==true and self.tv2:getIsScrolled()==false then
            return true
        else
            return false
        end
    end

    local iconW=80
    local iconY= 10
    if uiVersion == 2 then
        iconW = 70
        iconY = 20
    end
    local rdTb=FormatItem(cfg.r, true, true)
    for k1,v1 in pairs(rdTb) do
        local icon, iconScale = G_getItemIcon(v1, iconW, true, self.layerNum, checkTvScroll)
        icon:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
        icon:setAnchorPoint(ccp(0, 0))
        icon:setPosition(posX+(iconW+5)*(k1-1),iconY)
        cellBkg:addChild(icon)
        
        local numLabel = GetTTFLabel("x"..FormatNumber(v1.num), 20/iconScale)
        numLabel:setAnchorPoint(ccp(1, 0))
        numLabel:setPosition(icon:getContentSize().width-10, 5)
        icon:addChild(numLabel)
    end

    local function drawFun(tag,object)
        if curNum<maxNum then
            G_goToDialog(cfg.type, self.layerNum, true)
        else
            local function realSwitchSubTab(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data.hglx then
                    acHglxVoApi:updateData(sData.data.hglx)
                    -- playerVoApi:setGems(playerVoApi:getGems()-cfg.num)
                    FormatItem2(sData.data.hglx.reward,true,true)
                    self:update()
                end
            end
            G_dadian2("ac_hglx_task_"..cfg.index, canDrawNum)
            socketHelper:hglx_task(cfg.index, 1, realSwitchSubTab)
        end
    end
    local btnStr
    local btnImg1
    local btnImg2
    local btnPosX = self.bkgW-100
    local itemLbColor
    local itemScale = 0.8
    if curNum<maxNum then
        btnStr=getlocal("ac_zjzb_lb8")
        if uiVersion == 2 then
            btnImg1="newYear_btn_yellow.png"
            btnImg2="newYear_btnDown_yellow.png"
            itemLbColor = ccc3(112,55,55)
            itemScale = 1
            btnPosX = self.bkgW-110
        elseif uiVersion == 3 then
            btnImg1="newUI_btn5.png"
            btnImg2="newUI_btn5.png"
            itemScale = 1
        else
            btnImg1="BtnOkSmall.png"
            btnImg2="BtnOkSmall_Down.png"
        end
    else
        btnStr=getlocal("ac_anniversary2_btn_get")
        if uiVersion == 2 then
            btnImg1="newYear_btn_blue.png"
            btnImg2="newYear_btnDown_blue.png"
            itemScale = 1
            btnPosX = self.bkgW-110
        elseif uiVersion == 3 then
            btnImg1="newUI_btn6.png"
            btnImg2="newUI_btn6.png"
            itemScale = 1
        else
            btnImg1="BtnRechargeSmall.png"
            btnImg2="BtnRechargeSmall_Down.png"
        end
    end
    local buyItem=GetButtonItem(btnImg1, btnImg2, btnImg2,drawFun,1,btnStr,25,11)
    buyItem:setScale(itemScale)
    buyItem:setAnchorPoint(ccp(0.5,0))
    if itemLbColor then
        local itemLb = tolua.cast(buyItem:getChildByTag(11),"CCLabelTTF")
        if itemLb then
            itemLb:setColor(itemLbColor)
        end
    end
    local buyBtn = CCMenu:createWithItem(buyItem)
    buyBtn:setPosition(btnPosX,20)
    buyBtn:setTouchPriority(-(self.layerNum-1)*20-2)
    cellBkg:addChild(buyBtn)

    if curDrawNum>=maxDrawNum then
        buyItem:setEnabled(false)
    end

    local getLb=GetTTFLabel(getlocal("ac_oneshot_lb1",{curDrawNum,maxDrawNum}),G_getLS(20,16))
    getLb:setAnchorPoint(ccp(0.5,0.5))
    getLb:setPosition(btnPosX,cellH-35)
    cellBkg:addChild(getLb)
    if uiVersion == 2 then
        getLb:setColor(ccc3(244,135,57))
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