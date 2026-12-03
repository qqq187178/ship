acWlhTab1 = commonDialog:new()

function acWlhTab1:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    return nc
end

function acWlhTab1:init(layerNum, parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent
    
    self:initTableView()
    return self.bgLayer
end

function acWlhTab1:initTableView()
    local vo = acWlhVoApi:getAcVo()
    local cfg = vo.acCfg

    local giftStr=""
    if vo and vo.appear and vo.appear>1 then
        giftStr="_v"..vo.appear
    end

    local sy = G_VisibleSizeHeight-195
    
    local infoBKg=G_addScale9Sp(self.bgLayer, ccp(G_VisibleSizeWidth*0.5,sy), "ac_wlh_titleBkg.png", CCRect(45,25,1,1), CCSizeMake(630, 70), {anchorCcp=ccp(0.5,0.5)})
    G_addAcTime(self.bgLayer, vo.st, vo.et, ccp(infoBKg:getPositionX(),infoBKg:getPositionY()+10), {anchorCcp=ccp(0.5,0.5), type=1})
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_VisibleSizeWidth-50, infoBKg:getPositionY()), 3, "ac_wlh_tab1_info", {vStr=giftStr, paramTb={{},{},{}}})

    sy = sy - infoBKg:getContentSize().height+30
    local backSprite=self:addBoatSp(self.bgLayer, sy)

    sy = sy - backSprite:getContentSize().height - 5
    G_addWrapLb(self.bgLayer, ccp(G_VisibleSizeWidth-15,sy+10), getlocal("ac_wlh_lb4",{vo.hasNum}), G_getLS(22,18), 380, {anchorCcp=ccp(1,0), lbType="right"})
    G_addWrapLb(self.bgLayer, ccp(10,sy), getlocal("ac_wlh_lb2"), G_getLS(22,18), 350, {anchorCcp=ccp(0,1), fColor=G_ColorYellowPro})
    local curNum=cfg.probability[1]*100
    G_addWrapLb(self.bgLayer, ccp(G_VisibleSizeWidth-15,sy), getlocal("ac_wlh_lb3",{curNum,vo.curjl==cfg.probability[1] and 0 or vo.curjl}), G_getLS(22,18), 350, {anchorCcp=ccp(1,1), fColor=G_ColorYellowPro, lbType="right"})

    self:initPro(sy-135)

    sy = sy - 250
    G_addWrapLb(self.bgLayer, ccp(G_VisibleSizeWidth-15,sy), getlocal("ac_wlh_lb5",{vo.gems}), G_getLS(22,18), 350, {anchorCcp=ccp(1,0), fColor=G_ColorYellowPro, lbType="right"})

    local function logFun()
        local vo=acWlhVoApi:getAcVo()
        local cfg=vo.acCfg
        local battleStr=""
        local report=G_Json.decode(cfg.report)
        local isAttacker=true
        local data={data={report=report},isAttacker=isAttacker,isReport=true}
        battleScene:initData(data)
    end
    local buyItem1 = GetButtonItem("diancitanke_fightPlayBtn_down.png", "diancitanke_fightPlayBtn_down.png", "diancitanke_fightPlayBtn_down.png", logFun, 1)
    buyItem1:setScale(0.65)
    buyItem1:setAnchorPoint(ccp(0,1))
    local buyBtn1 = CCMenu:createWithItem(buyItem1)
    buyBtn1:setPosition(30,backSprite:getContentSize().height-10)
    buyBtn1:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    backSprite:addChild(buyBtn1)

    sy = sy - 40
    local cfg=vo.acCfg
    self.tvLen=#cfg.boxList
    self.tvH=220
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(640,sy), nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.tv:setAnchorPoint(ccp(0, 0))
    self.tv:setPosition(0, 30)
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv)

    self:updateUI()
end

function acWlhTab1:initPro(sy)
    local vo=acWlhVoApi:getAcVo()
    local cfg=vo.acCfg
    local bkgSx = 55

    local rechTb=G_clone(cfg.rechargeNum)
    table.remove(rechTb,1)
    local maxNum=rechTb[#rechTb]
    local curNum=G_getDFProNum(vo.gems, maxNum, rechTb)
    local bkgSp,proSp,proLb = G_addPro(self.bgLayer, ccp(bkgSx, sy), "ac_wlh_pro.png", "ac_wlh_pro_bkg.png", curNum, maxNum)
    local bkgW=bkgSp:getContentSize().width
    local bkgH=bkgSp:getContentSize().height
    local midW=bkgW/(#rechTb-1)

    for k,v in pairs(rechTb) do
        local num_gl=cfg.probability[k+1]
        local sx= bkgSx + midW*(k-1)

        if false then
        else
            local bkgSp
            if k%2==1 then
                bkgSp=G_addSp(self.bgLayer, ccp(sx,sy+18), "ac_wlh_kuang.png", {anchorCcp=ccp(0.5, 0)})
                local kx=bkgSp:getContentSize().width*0.5
                G_addWrapLb(bkgSp, ccp(kx,27), getlocal("ac_wlh_lb6"), G_getLS(18,14), bkgSp:getContentSize().width-6, {anchorCcp=ccp(0.5,0), lbType="center"})
                G_addLb(bkgSp, ccp(kx,8), getlocal("ac_ghost_lb3",{num_gl*100}), 18, {anchorCcp=ccp(0.5,0), fColor=G_ColorYellowPro2})
                G_addLb(self.bgLayer, ccp(sx,sy-8), v, 22, {anchorCcp=ccp(0.5,1)})
            else
                bkgSp=G_addSp(self.bgLayer, ccp(sx,sy-15), "ac_wlh_kuang2.png", {anchorCcp=ccp(0.5, 1)})
                local kx=bkgSp:getContentSize().width*0.5
                G_addWrapLb(bkgSp, ccp(kx,6), getlocal("ac_wlh_lb6"), G_getLS(18,14), bkgSp:getContentSize().width-6, {anchorCcp=ccp(0.5,0), lbType="center"})
                G_addLb(bkgSp, ccp(kx,25), getlocal("ac_ghost_lb3",{num_gl*100}), 18, {anchorCcp=ccp(0.5,0), fColor=G_ColorYellowPro2})
                G_addLb(self.bgLayer, ccp(sx,sy+10), v, 22, {anchorCcp=ccp(0.5,0)})
            end
            
            local arrowSp=G_addSp(self.bgLayer, ccp(sx,sy), "ac_wlh_arrow.png", {anchorCcp=ccp(0.5, 0.5)})
        end
    end
end

function acWlhTab1:eventHandler(handler, fn, idx, cel)
    if fn == "numberOfCellsInTableView" then
        return self.tvLen
    elseif fn == "tableCellSizeForIndex" then
        return CCSizeMake(640, self.tvH)
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()

        self:initCell(cell,idx)
        
        return cell
    elseif fn == "ccTouchBegan" then
        self.isMoved = false
        return true
    elseif fn == "ccTouchMoved" then
        self.isMoved = true
    elseif fn == "ccTouchEnded" then
    end
end

function acWlhTab1:initCell(cell,idx)
    local vo=acWlhVoApi:getAcVo()
    local cfg=vo.acCfg
    local info=cfg.boxList[idx+1]
    
    local cellW=620
    local cellH=self.tvH
    local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("ac_common_infoBkg1.png", CCRect(10, 10, 1, 1), function () end)
    backSprie:setContentSize(CCSizeMake(cellW, cellH))
    backSprie:setAnchorPoint(ccp(0.5, 0))
    backSprie:setPosition(G_VisibleSizeWidth*0.5,0)
    cell:addChild(backSprie)

    local giftStrTb = {"ac_pfzm_box3.png","ac_pfzm_box2.png","ac_pfzm_box1.png"}
    local colorTb = {G_ColorPurple,G_ColorBlue,G_ColorEquipGreen}
    local giftBox = CCSprite:createWithSpriteFrameName(giftStrTb[idx+1] or "ac_pfzm_box1.png")
    -- giftBox:setScale(0.8)
    giftBox:setAnchorPoint(ccp(0,1))
    giftBox:setPosition(0,cellH-10)
    backSprie:addChild(giftBox)

    local giftStr=""
    if vo and vo.appear and vo.appear>1 then
        giftStr="_v"..vo.appear
    end
    local giftLb=GetTTFLabel(getlocal("ac_wlh_box_name"..(idx+1)..giftStr,{info.limit-vo.buy[idx+1],info.limit}),G_getLS(25,18))
    giftLb:setAnchorPoint(ccp(0, 0.5))
    giftLb:setPosition(ccp(120, cellH-60))
    backSprie:addChild(giftLb)
    giftLb:setColor(colorTb[idx+1] or G_ColorOrange)

    local lastNum=info.limit-vo.buy[idx+1]
    local lastLb=GetTTFLabel(getlocal("ac_allianceshare_lab11",{lastNum,info.limit}),G_getLS(25,18))
    lastLb:setAnchorPoint(ccp(0,1))
    lastLb:setPosition(120,cellH-80)
    backSprie:addChild(lastLb)

    local function buyFun()
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.wlh then
                acWlhVoApi:updateData(sData.data.wlh)

                local playerGem=playerVoApi:getGems()
                playerVoApi:setGems(playerGem-info.price*self.buyNum)

                G_dadian2("ac_wlh_buy_"..(idx+1),self.buyNum)

                FormatItem2(sData.data.wlh.reward,true,true)
                self:updateUI()
            end
        end
        local function sureFun(buyNum)
            self.buyNum=buyNum
            socketHelper:wlh_buy(idx+1,buyNum,realSwitchSubTab)
        end
        -- G_checkGem(info.price,getlocal("ac_jhxg_lb4",{info.price}),self.layerNum,sureFun)

        local function gotoChargeFun()
            G_goToDialog("gb",self.layerNum,true)
        end
        if playerVoApi:getGems()<info.price then
            smallDialog:initSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), gotoChargeFun, getlocal("dialog_title_prompt"), getlocal("noEnoughGold"), nil, self.layerNum + 1)
        else
            local td = acWlhBuyDialog:new()
            local playerGem=playerVoApi:getGems()
            local canBuyNum=math.floor(playerGem/info.price)
            local maxNum=math.min(canBuyNum,lastNum)
            td:init(self.layerNum+1,sureFun,1,maxNum,info.price)
        end
    end
    local buyItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",buyFun,nil,getlocal("buy"),25)
    buyItem:setAnchorPoint(ccp(1,0))
    buyItem:setScale(0.8)
    local buyMenu=CCMenu:createWithItem(buyItem)
    buyMenu:setPosition(cellW-10,cellH-100)
    buyMenu:setTouchPriority(-(self.layerNum-1)*20-2)
    backSprie:addChild(buyMenu)

    if lastNum<1 then
        buyItem:setEnabled(false)
    end

    local goldIconAddH=18
    local goldIcon1 = CCSprite:createWithSpriteFrameName("IconGold.png")
    goldIcon1:setAnchorPoint(ccp(0,0.5))
    goldIcon1:setPosition(buyItem:getContentSize().width/2+10,buyItem:getContentSize().height+goldIconAddH)
    buyItem:addChild(goldIcon1)

    local costLb1 = GetTTFLabel(info.price, 25)
    costLb1:setAnchorPoint(ccp(1,0.5))
    costLb1:setPosition(ccp(buyItem:getContentSize().width/2,buyItem:getContentSize().height+goldIconAddH))
    buyItem:addChild(costLb1)
    self.costLb1=costLb1

    local rdLb=GetTTFLabel(getlocal("ac_pfzm_lb3"),G_getLS(20,16))
    rdLb:setAnchorPoint(ccp(0, 0))
    rdLb:setPosition(ccp(10, 80))
    backSprie:addChild(rdLb)

    local function checkTvScroll()
        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            return true
        else
            return false
        end
    end
    local iconW=60
    local iconW2=50
    local rd=self:getRankRd(idx)
    if rd then
        local rd2=FormatItem(rd,true,true)[1]
        local icon,iconScale=G_getItemIcon(rd2,iconW,true,self.layerNum,checkTvScroll,nil,nil,nil,nil,true)
        icon:setTouchPriority(-(self.layerNum-1)*20-2)
        icon:setAnchorPoint(ccp(0,0))
        icon:setPosition(10,10)
        backSprie:addChild(icon)
    end
    -- local numLb=GetTTFLabel("x"..FormatNumber(rd2.num),20)
    -- numLb:setAnchorPoint(ccp(1,0))
    -- numLb:setScale(1/iconScale*0.5)
    -- numLb:setPosition(icon:getContentSize().width-5,5)
    -- icon:addChild(numLb)

    local rdLb2=GetTTFLabel(getlocal("ac_pfzm_lb4"),G_getLS(20,18))
    rdLb2:setAnchorPoint(ccp(0, 0))
    rdLb2:setPosition(ccp(G_getLS(100,200), 80))
    backSprie:addChild(rdLb2)

    local rd=self:getRankRd2(idx)
    for k2,v2 in pairs(FormatItem(rd,true,true)) do
      local icon,iconScale
      icon,iconScale=G_getItemIcon(v2,iconW2,true,self.layerNum,checkTvScroll,nil,nil,nil,nil,true)
      icon:setTouchPriority(-(self.layerNum-1)*20-2)
      icon:setAnchorPoint(ccp(0,0))
      icon:setPosition(100+(k2-1)*(iconW2+0),10)
      backSprie:addChild(icon)
      -- local numLb=GetTTFLabel("x"..FormatNumber(v2.num),20)
      -- numLb:setAnchorPoint(ccp(1,0))
      -- numLb:setScale(1/iconScale*0.5)
      -- numLb:setPosition(icon:getContentSize().width-5,5)
      -- icon:addChild(numLb)
    end
    
end

function acWlhTab1:addBoatSp(cell, sy)
    local vo=acWlhVoApi:getAcVo()
    local cfg=vo.acCfg

    local bkgStr="public/acwlh_tab_bkg.jpg"
    if vo and vo.appear and vo.appear>1 then
        if vo.appear==2 then
            bkgStr="public/acHdlzBkg2.jpg"
        else
            bkgStr="public/acwlh_tab_bkg"..vo.appear..".jpg"
        end
    end

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888) 
    local bg=CCSprite:create(bkgStr)
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    bg:setAnchorPoint(ccp(0.5,1))
    bg:setScaleX(628/bg:getContentSize().width)
    bg:setPosition(G_VisibleSizeWidth*0.5,sy)
    cell:addChild(bg)

    local skinAddAtt=boatSkinVoApi:getSkinAddAtt(cfg.showSkinId)
    if (#skinAddAtt)>0 then
        local rightBgHeight = 30
        for k,v in pairs(skinAddAtt) do
            local attNameLb = GetTTFLabelWrap(getlocal("superEquip_attUp_"..v[1]),G_getLS(20,16),CCSizeMake(82,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
            rightBgHeight = rightBgHeight + attNameLb:getContentSize().height + 5
        end

        local giftStr=""
        if vo and vo.appear and vo.appear>1 then
            giftStr="_v"..vo.appear
        end
        local activeLb = GetTTFLabelWrap(getlocal("ac_wlh_lb1"..giftStr),G_getLS(22,16),CCSizeMake(400,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
        activeLb:setAnchorPoint(ccp(1,1))
        activeLb:setPosition(bg:getContentSize().width-10,bg:getContentSize().height-5)
        bg:addChild(activeLb)

        local attPosY = activeLb:getPositionY()-activeLb:getContentSize().height-10
        for k,v in pairs(skinAddAtt) do
            local attNameLb = GetTTFLabelWrap(getlocal("superEquip_attUp_"..v[1]),G_getLS(20,16),CCSizeMake(130,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
            attNameLb:setAnchorPoint(ccp(1,1))
            -- attNameLb:setColor(G_subTitleColor)
            bg:addChild(attNameLb)

            local attValueLb = GetTTFLabel(redEquipVoApi:getEffectValueStr(v[1],v[2]),G_getLS(20,16))
            attValueLb:setAnchorPoint(ccp(0,0.5))
            attValueLb:setColor(G_ColorEquipGreen)
            bg:addChild(attValueLb)

            if k==1 or k==3 or k==5 then
                attNameLb:setPosition(350,attPosY)
            elseif k==2 or k==4 or k==6 then
                attNameLb:setPosition(535,attPosY)
            end
            attValueLb:setPosition(attNameLb:getPositionX(),attNameLb:getPositionY()-attNameLb:getContentSize().height/2)
            if k==2 or k==4 then
                attPosY = attPosY - attNameLb:getContentSize().height - 10
            end
        end
    end
    return bg
end

function acWlhTab1:getCfg(idx)
    local vo=acWlhVoApi:getAcVo()
    return vo.acCfg.boxList[idx+1]
end

function acWlhTab1:getRankRd(idx)
    return self:getCfg(idx).r
end

function acWlhTab1:getRankRd2(idx)
    local vo=acWlhVoApi:getAcVo()
    local idxStr=self:getCfg(idx).pool
    return vo.acCfg[idxStr]
end

function acWlhTab1:updateUI()
    local vo = acWlhVoApi:getAcVo()
    local cfg = vo.acCfg
    
    local recordPoint=self.tv:getRecordPoint()
    self.tv:reloadData()
    self.tv:recoverToRecordPoint(recordPoint)

end

function acWlhTab1:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
end
