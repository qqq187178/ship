acPfzmTab1 = commonDialog:new()

function acPfzmTab1:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    return nc
end

function acPfzmTab1:init(layerNum, parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent
    
    self:initTableView()
    return self.bgLayer
end

function acPfzmTab1:initTableView()

    local vo = acPfzmVoApi:getAcVo()

    local desStr="ac_pfzm_desc"
    self.bkgStr="public/acPfzmBkg.jpg"
    local bkgW=640
    local bkgH=206
    local posY = G_VisibleSizeHeight - 160
    self.tvH=220 -- cell的高度
    local timeLbColor
    local timeLbX = bkgW*0.5
    local timeLbY = bkgH-2
    local desTvX = 160
    local desTvY = 60
    local infoBtnY = bkgH - 30
    local desLbColor
    local hasLbColor
    local hasLbX,hasLbY = 490,20
    local infoBtn,infoBtnDown = "new_info_btn.png","new_info_btn_down.png"
    local buyPic,buyPicDown = "acPdd_btn3.png", "acPdd_btn4.png"
    local buyBtnFont = G_getLS(25,20)
    local descTvWidth = 390
    if vo and vo.appear and vo.appear>=1 then
        self.bkgStr="public/acPfzmBkg"..vo.appear..".jpg"
        desStr="ac_pfzm_desc_v39"
        if vo.appear >= 1 then
            self.tvH=205
            posY = posY+80
            desTvX = 290
            descTvWidth = 330
            timeLbX = desTvX + (descTvWidth/2) - 20
            infoBtnY = timeLbY - 7
            desLbColor = ccc3(244, 237, 154)
            timeLbColor = G_ColorWhite
        end
    end
    local backSprite=G_addSp_noPlist(self.bgLayer, self.bkgStr, ccp(G_SW/2,posY), {noTouch=true,anchorCcp=ccp(0.5,1), childNum=0})
    self.bkg=backSprite

    if vo.acCfg.showSkinId and backSprite then
        local showSkinId = vo.acCfg.showSkinId
        local showCfg = {
            s66={scale=1.3, anchorCcp=ccp(0, 0), spPos=ccp(20, 0)},
            s68={scale=1.3, spPos=ccp(50, 0)},
            s70={scale=1.1},
            s71={scale=1.15, spPos=ccp(100, 0)},
            s72={scale=1.2, spPos=ccp(50, 0)},
            s73={scale=1.2, spPos=ccp(50, 0)},
            s74={scale=1.3, spPos=ccp(50, 0)},
            s77={scale=1.3, spPos=ccp(0, 30)},
            s79={scale=1.3, spPos=ccp(30, -36)},
            s81={scale=1.3, spPos=ccp(0, 0)},
            s82={scale=1.3, spPos=ccp(0, -20)},
            s85={scale=1.3, spPos=ccp(0, -50)},
            s86={scale=1.3, spPos=ccp(20, 20)},
            s87={scale=1.4, spPos=ccp(25, 25)},
            s93={scale=1.3, spPos=ccp(50, 0)},
            s94={scale=1.3, spPos=ccp(50, 0)},
            s95={scale=0.75, spPos=ccp(50, 40)},
            s96={scale=1, spPos=ccp(15, 0)},
            s97={scale=1, spPos=ccp(40, 0)},
            s98={scale=1, spPos=ccp(40, 0)},
            s99={scale=0.8, spPos=ccp(120, 30)},
            s100={scale=1, spPos=ccp(40, 0)},
            s101={scale=0.9, spPos=ccp(40, 0)},
        }
        local effPos, effAnchor, effScale = ccp(0, 0), ccp(0, 0), 1.3
        if showCfg["s"..showSkinId] then
            effPos = showCfg["s"..showSkinId].spPos or ccp(0, 0)
            effAnchor = showCfg["s"..showSkinId].anchorCcp or ccp(0, 0)
            effScale = showCfg["s"..showSkinId].scale or 1
        end

        if showSkinId == 69 then
        else
            local skinCfg = baseSkinVoApi:getSkinCfgById(showSkinId)
            local baseIcon = G_addSp(backSprite, effPos, skinCfg.pic, {anchorCcp=effAnchor, scale=effScale, childNum=1})
            if skinCfg.id then
                local parentSp = G_getMainBuildAddSkin(skinCfg.id,baseIcon, nil, false)
                baseIcon:setOpacity(0)
            end
        end
    end

    local acVo = acPfzmVoApi:getAcVo()
    local timeStr = activityVoApi:getActivityTimeStr(acVo.st, acVo.acEt)
    local messageLabel = GetTTFLabel(timeStr, G_t21)
    messageLabel:setAnchorPoint(ccp(0.5, 1))
    messageLabel:setPosition(timeLbX,timeLbY)
    backSprite:addChild(messageLabel)
    if timeLbColor then
        messageLabel:setColor(timeLbColor)
    end
    
    local desTv, desLabel = G_LabelTableView(CCSizeMake(descTvWidth, 100), getlocal(desStr), G_t5, kCCTextAlignmentLeft)
    backSprite:addChild(desTv)
    desTv:setPosition(desTvX,desTvY)
    desTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    desTv:setMaxDisToBottomOrTop(80)
    desLabel:setFontSize(20)
    if desLbColor then
        desLabel:setColor(desLbColor)
    end

    local cfg = vo.acCfg
    if cfg and cfg.isSpecial and cfg.isSpecial == 1 then
        desTv:setVisible(false)
        local gjth = G_addSp(backSprite,ccp(432,106),"ac_pfzm_v41_gj.png",{anchorCcp = ccp(0.5,0.5)})
        G_addWrapLb(gjth,ccp(G_getW(gjth) / 2,16),getlocal("ac_pfzm_v41_th1"),G_getLS(28,24),350,{fColor = ccc3(252,255,156),anchorCcp = ccp(0.5,0.5),lbType = "center",lbTypeV = "center", isBold = true})
    end

    local costItem=acPfzmVoApi:getFuncPropItem()
    local hasIcon = CCSprite:createWithSpriteFrameName(costItem.pic)
    hasIcon:setAnchorPoint(ccp(0,0.5));
    hasIcon:setScale(50/hasIcon:getContentSize().height)
    hasIcon:setPosition(hasLbX, hasLbY)
    backSprite:addChild(hasIcon, 2)
    if vo and vo.appear then
        if vo.appear == 6  then
            hasIcon:setPositionX(160)
        elseif vo.appear == 9 then
            hasIcon:setPositionX(180)
        end
    end

    local hasLb = GetTTFLabel("",20)
    hasLb:setAnchorPoint(ccp(0,0.5))
    hasLb:setPosition(hasIcon:getPositionX()+hasIcon:getContentSize().width*hasIcon:getScale()+5, hasIcon:getPositionY())
    backSprite:addChild(hasLb, 2)
    self.hasLb=hasLb
    if hasLbColor then
        hasLb:setColor(hasLbColor)
    end

    local function clickResSpHandler()
        propInfoDialog:create(sceneGame,costItem,self.layerNum+1,nil,nil,nil,nil,nil,nil,true)
    end
    local touchSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,1,1),clickResSpHandler)
    touchSp:setContentSize(CCSizeMake(140,45))
    touchSp:setAnchorPoint(ccp(0,0.5))
    touchSp:setPosition(hasIcon:getPositionX(), hasIcon:getPositionY())
    touchSp:setTouchPriority(-(self.layerNum-1)*20-6)
    touchSp:setOpacity(0)
    backSprite:addChild(touchSp,1)

    local function logFun()
        local function callback(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then 
                if sData.data.report and #sData.data.report==0 then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_bjbz_no_history"),30)
                    do return end
                end

                local record={}
                if sData.data.report then
                    for k,v in pairs(sData.data.report) do
                      
                      local reward={}
                      local rdTb=FormatItem2(v[3][1])
                      for m,n in pairs(rdTb) do
                          table.insert(reward,n)
                      end
                      local colorTb={nil,G_ColorYellowPro,nil}
                      table.insert(record,{award=reward,time=v[1],desc=getlocal("ac_zysc_btnLb",{v[2]}),colorTb=colorTb})
                    end
                end
                local function sortFunc(a,b)
                    if a and b and a.time and b.time then
                        return tonumber(a.time)>tonumber(b.time)
                    end
                end
                table.sort(record,sortFunc)
                local recordCount=SizeOfTable(record)
                if recordCount==0 then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_bjbz_no_history"),30)
                    do return end
                end
                local function confirmHandler()
                end
                require "luascript/script/game/scene/gamedialog/activityAndNote/acMingjiangpeiyangSmallDialog"
                acMingjiangpeiyangSmallDialog:showRewardsRecordDialog("TankInforPanel.png",CCSizeMake(550,G_VisibleSizeHeight-300),CCRect(130, 50, 1, 1),getlocal("ac_pfzm_lb2"),record,false,self.layerNum+1,confirmHandler,true,10)
            end
        end
        socketHelper:pfzm_getReportLog(callback)
    end
    local buyItem1 = GetButtonItem6("adj_icon_record.png", logFun)
    buyItem1:setAnchorPoint(ccp(0.5,0))
    local buyBtn1 = CCMenu:createWithItem(buyItem1)
    buyBtn1:setPosition(ccp(40, 7))
    buyBtn1:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    backSprite:addChild(buyBtn1, 2)

    local tabStr={"\n",getlocal("ac_pfzm_info4_v39"),"\n\t",getlocal("ac_pfzm_info3_v39"),"\n\t",getlocal("ac_pfzm_info2_v39"),"\n\t",getlocal("ac_pfzm_info1_v39")}

    local function touch(tag,object)
        local sd=smallDialog:new()
        local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,nil,nil,nil,true)
        sceneGame:addChild(dialogLayer,self.layerNum+1)
        dialogLayer:setPosition(ccp(0,0))
    end
    local menuItemDesc=GetButtonItem(infoBtn,infoBtnDown,infoBtnDown,touch,nil,nil,0)
    menuItemDesc:setAnchorPoint(ccp(0.5,0.5))
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
    menuDesc:setPosition(ccp(bkgW - 40, infoBtnY))
    backSprite:addChild(menuDesc,1) 

    local tvHeight = posY - 10 - G_getH(backSprite) - 5
    local cfg=vo.acCfg
    self.tvLen=#cfg.boxList
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(640,tvHeight), nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.tv:setAnchorPoint(ccp(0, 0))
    self.tv:setPosition(0, 10)
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv, 2)

    self:updateUI()
end

function acPfzmTab1:eventHandler(handler, fn, idx, cel)
    if fn == "numberOfCellsInTableView" then
        return self.tvLen
    elseif fn == "tableCellSizeForIndex" then
        return CCSizeMake(640, self.tvH+6)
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

function acPfzmTab1:initCell(cell,idx)
    local vo=acPfzmVoApi:getAcVo()
    local cfg=vo.acCfg
    local info=cfg.boxList[idx+1]
    
    local cellW=630
    local cellH=self.tvH
    local backSprie
    if vo.appear >= 1 then
        backSprie = CCSprite:createWithSpriteFrameName("ac_pfzm_v"..vo.appear.."_tab1_cellBkg.png")
        backSprie:setContentSize(CCSizeMake(cellW, cellH))
    end
    backSprie:setAnchorPoint(ccp(0.5, 0))
    backSprie:setPosition(G_VisibleSizeWidth*0.5,3)
    cell:addChild(backSprie)

    local giftStrTb = {"ac_pfzm_box3.png","ac_pfzm_box2.png","ac_pfzm_box1.png"}
    local colorTb = {G_ColorPurple,G_ColorBlue,G_ColorEquipGreen}
    local giftBox = CCSprite:createWithSpriteFrameName(giftStrTb[idx+1] or "ac_pfzm_box1.png")
    -- giftBox:setScale(0.8)
    giftBox:setAnchorPoint(ccp(0,1))
    giftBox:setPosition(0,cellH-5)
    backSprie:addChild(giftBox)

    -- if vo and vo.appear and vo.appear >= 1 then
    --     giftBox:setPosition(0,cellH+10)
    -- end

    local giftStr="_v27"
    local giftLb=GetTTFLabelWrap(getlocal("ac_pfzm_box_name"..(idx+1)..giftStr,{info.limit-vo.buy[idx+1],info.limit}),G_getLS(25,18),CCSizeMake(340,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    giftLb:setAnchorPoint(ccp(0, 1))
    giftLb:setPosition(ccp(120, cellH-20))
    backSprie:addChild(giftLb)
    giftLb:setColor(colorTb[idx+1] or G_ColorOrange)

    local lastNum=info.limit-vo.buy[idx+1]
    local lastLb=GetTTFLabel(getlocal("ac_allianceshare_lab11",{lastNum,info.limit}),G_getLS(25,18))
    lastLb:setAnchorPoint(ccp(0,1))
    lastLb:setPosition(120, giftLb:getPositionY() - G_getH(giftLb) - 10)
    backSprie:addChild(lastLb)

    local function buyFun()
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.pfzm then
                acPfzmVoApi:updateData(sData.data.pfzm)

                local playerGem=playerVoApi:getGems()
                playerVoApi:setGems(playerGem-info.price*self.buyNum)

                G_dadian2("ac_pfzm_buy_"..(idx+1),self.buyNum)

                FormatItem2(sData.data.pfzm.r,true,true)
                self:updateUI()
            end
        end
        local function sureFun(buyNum)
            self.buyNum=buyNum
            socketHelper:pfzm_shop(idx+1,buyNum,realSwitchSubTab)
        end
        -- G_checkGem(info.price,getlocal("ac_jhxg_lb4",{info.price}),self.layerNum,sureFun)

        local function gotoChargeFun()
            G_goToDialog("gb",self.layerNum,true)
        end
        if playerVoApi:getGems()<info.price then
            smallDialog:initSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), gotoChargeFun, getlocal("dialog_title_prompt"), getlocal("noEnoughGold"), nil, self.layerNum + 1)
        else
            -- local td = acPfzmBuyDialog:new()
            -- local playerGem=playerVoApi:getGems()
            -- local canBuyNum=math.floor(playerGem/info.price)
            -- local maxNum=math.min(canBuyNum,lastNum)
            -- td:init(self.layerNum+1,sureFun,1,maxNum,info.price)

            local shopProp = {FormatItem({u={gems=1}},nil,true)[1]} -- 兑换道具
            local costItemNumTb = {info.price} -- 价格
            local getProp = {pfzm={}}
            getProp.pfzm["box"..(idx+1)]=1
        
            local playerGem=playerVoApi:getGems()
            local canBuyNum=math.floor(playerGem/info.price)
            local maxNum=math.min(canBuyNum,lastNum) -- 最大购买数量
            
            G_showPropExchangeSD(self.layerNum+1,getProp,shopProp,costItemNumTb,{callback=sureFun,maxNum=maxNum,btnLable="code_gift",isChristmas=(vo.version==7 or vo.version==8)})
        end
    end
    local btnPic,btnPicDown = "newUI_btn6.png","newUI_btn6.png"
    local btnScale = 1
    local btnY = cellH - 100
    local buyItem=GetButtonItem(btnPic,btnPicDown,btnPicDown,buyFun,nil,getlocal("buy"),22, 11)
    buyItem:setAnchorPoint(ccp(0.5,0))
    buyItem:setScale(btnScale)
    local buyMenu=CCMenu:createWithItem(buyItem)
    buyMenu:setPosition(cellW- buyItem:getContentSize().width * btnScale * 0.5 - 10, btnY)
    buyMenu:setTouchPriority(-(self.layerNum-1)*20-2)
    backSprie:addChild(buyMenu)

    if lastNum<1 then
        buyItem:setEnabled(false)
    end

    local goldIconAddH=18
    local goldIcon1 = CCSprite:createWithSpriteFrameName("IconGold.png")
    goldIcon1:setAnchorPoint(ccp(0,0.5))
    goldIcon1:setPosition(buyItem:getContentSize().width * 0.5 +10,buyItem:getContentSize().height+goldIconAddH)
    buyItem:addChild(goldIcon1)

    local costLb1 = GetTTFLabel(info.price, 22)
    costLb1:setAnchorPoint(ccp(1,0.5))
    costLb1:setPosition(ccp(buyItem:getContentSize().width * 0.5,goldIcon1:getPositionY()))
    buyItem:addChild(costLb1)
    self.costLb1=costLb1

    if cfg and cfg.isSpecial and cfg.isSpecial == 1 then
        costLb1:setString(getlocal("ac_pfzm_v41_gjj",{info.price}))
        costLb1:setAnchorPoint(ccp(1,0.5))
        costLb1:setPosition(ccp(G_getPx(goldIcon1) - 10,buyItem:getContentSize().height+10))
        goldIcon1:setPositionY(buyItem:getContentSize().height+10)
        
        buyMenu:setPositionY(cellH- 115)
        local goldIcon1_th = CCSprite:createWithSpriteFrameName("IconGold.png")
        goldIcon1_th:setAnchorPoint(ccp(0,0.5))
        goldIcon1_th:setPosition(buyItem:getContentSize().width * 0.5 +10,buyItem:getContentSize().height+38)
        buyItem:addChild(goldIcon1_th)
    
        local costLb1_th = GetTTFLabel(info.showPrice, 22)
        costLb1_th:setAnchorPoint(ccp(1,0.5))
        costLb1_th:setPosition(ccp(buyItem:getContentSize().width * 0.5,goldIcon1_th:getPositionY()))
        buyItem:addChild(costLb1_th)
        G_addSp(buyItem, ccp(buyItem:getContentSize().width * 0.5 - 43, goldIcon1_th:getPositionY()), "redline.jpg", {anchorCcp=ccp(0,0.5), scaleX=90/4})
    end


    local lbY = 65
    local rdLb=GetTTFLabel(getlocal("ac_pfzm_lb3"), 18)
    rdLb:setAnchorPoint(ccp(0, 0))
    rdLb:setPosition(ccp(10, lbY))
    backSprie:addChild(rdLb)

    local function checkTvScroll()
        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            return true
        else
            return false
        end
    end
    local iconW=40
    local iconW2=40
    local iconY = 12
    local rd=self:getRankRd(idx)
    local rd2=FormatItem(rd,true,true)[1]
    local icon,iconScale=G_getItemIcon(rd2,iconW,true,self.layerNum,checkTvScroll,nil,nil,nil,nil,true)
    icon:setTouchPriority(-(self.layerNum-1)*20-2)
    icon:setAnchorPoint(ccp(0,0))
    icon:setPosition(10,iconY)
    backSprie:addChild(icon)
    -- local numLb=GetTTFLabel("x"..FormatNumber(rd2.num),20)
    -- numLb:setAnchorPoint(ccp(1,0))
    -- numLb:setScale(1/iconScale*0.5)
    -- numLb:setPosition(icon:getContentSize().width-5,5)
    -- icon:addChild(numLb)

    local rdLb2=GetTTFLabelWrap(getlocal("ac_pfzm_lb4"),18,CCSizeMake(250,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    rdLb2:setAnchorPoint(ccp(0, 0))
    rdLb2:setPosition(ccp(G_getLS(100,200), lbY))
    backSprie:addChild(rdLb2)

    if vo and vo.appear and (vo.appear==3 or vo.appear==16 or vo.appear==17 or vo.appear==18 or vo.appear==19 or vo.appear == 20 or vo.appear == 21 or vo.appear == 30 or vo.appear == 31 or vo.appear == 32 or vo.appear == 33) then
        rdLb:setPosition(ccp(10, 60))
        rdLb2:setPosition(ccp(G_getLS(100,200), 60))
    end

    local rd=self:getRankRd2(idx)
    for k2,v2 in pairs(FormatItem(rd,true,true)) do
      local icon,iconScale
      icon,iconScale=G_getItemIcon(v2,iconW2,true,self.layerNum,checkTvScroll,nil,nil,nil,nil,true)
      icon:setTouchPriority(-(self.layerNum-1)*20-2)
      icon:setAnchorPoint(ccp(0,0))
      icon:setPosition(100+(k2-1)*(iconW2+3),iconY)
      backSprie:addChild(icon)
      -- local numLb=GetTTFLabel("x"..FormatNumber(v2.num),20)
      -- numLb:setAnchorPoint(ccp(1,0))
      -- numLb:setScale(1/iconScale*0.5)
      -- numLb:setPosition(icon:getContentSize().width-5,5)
      -- icon:addChild(numLb)
    end

    --特惠 特殊处理
    if cfg and cfg.isSpecial and cfg.isSpecial == 1 then
        local th = G_addSp(backSprie,ccp(-10,G_getH(backSprie) - 8),"ac_pfzm_v41_th.png",{anchorCcp = ccp(0,1)})
        G_addWrapLb(th,ccp(G_getW(th) / 2,G_getH(th) / 2),getlocal("ac_pfzm_v41_th"),16,G_getW(th),{anchorCcp = ccp(0.5,0.5),lbType = "center",lbTypeV = "center"})
    end
end

function acPfzmTab1:getCfg(idx)
    local vo=acPfzmVoApi:getAcVo()
    return vo.acCfg.boxList[idx+1]
end

function acPfzmTab1:getRankRd(idx)
    return self:getCfg(idx).r
end

function acPfzmTab1:getRankRd2(idx)
    local vo=acPfzmVoApi:getAcVo()
    local idxStr=self:getCfg(idx).pool
    return vo.acCfg[idxStr]
end

function acPfzmTab1:updateUI()
    local recordPoint=self.tv:getRecordPoint()
    self.tv:reloadData()
    self.tv:recoverToRecordPoint(recordPoint)

    local costItem=acPfzmVoApi:getFuncPropItem()
    local bagNum=bagVoApi:getItemNumId(costItem.id)
    self.hasLb:setString(bagNum)
end

function acPfzmTab1:dispose()
    G_rj(self.bkgStr)
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
end
