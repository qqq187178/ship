acPfzmTab2 = commonDialog:new()

function acPfzmTab2:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    return nc
end

function acPfzmTab2:init(layerNum, parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent
    
    self:initTableView()
    return self.bgLayer
end

function acPfzmTab2:initTableView()

    local vo = acPfzmVoApi:getAcVo()

    local desStr="ac_pfzm_desc"
    local bkgStr="public/acPfzmBkg.jpg"
    local bkgW=640
    local bkgH=206
    local posY = G_VisibleSizeHeight - 160
    self.tvH=160
    local timeLbColor
    local timeLbX = bkgW*0.5
    local timeLbY = bkgH-2
    local desTvX = 160
    local desTvY = 60
    local infoBtnY = bkgH - 30
    local desLbColor
    local hasLbX,hasLbY = 20,20
    local descTvWidth = 390
    local infoBtn,infoBtnDown = "new_info_btn.png","new_info_btn_down.png"
    if vo and vo.appear and vo.appear>=1 then
        desStr="ac_pfzm_desc_v39"
        bkgStr="public/acPfzmBkg"..vo.appear..".jpg"
        self.tvH=160
        posY = posY+80
        desTvX = 290
        descTvWidth = 330
        timeLbX = desTvX + (descTvWidth/2) - 20
        infoBtnY = timeLbY - 15
        desLbColor = ccc3(244, 237, 154)
        timeLbColor = G_ColorWhite
        
    end

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888) 
    local backSprite=CCSprite:create(bkgStr)
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    backSprite:setAnchorPoint(ccp(0.5,1))
    backSprite:setPosition(G_VisibleSizeWidth*0.5, posY)
    self.bgLayer:addChild(backSprite)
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
    
    local desc = getlocal(desStr)
    local acProp = FormatItem(vo.acCfg.showItem)[1]
    desc =  getlocal("ac_pfzm_tab2_desc_v39")
    local tabStr = {"\n",getlocal("ac_pfzm_tab2_info2_v39"),"\n\t",getlocal("ac_pfzm_tab2_info1_v39")}
    
    local desTv, desLabel = G_LabelTableView(CCSizeMake(descTvWidth, 100), desc, G_t5, kCCTextAlignmentLeft)
    backSprite:addChild(desTv)
    desTv:setPosition(desTvX,desTvY)
    desTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    desTv:setMaxDisToBottomOrTop(80)
    desLabel:setFontSize(20)
    if desLbColor then
        desLabel:setColor(desLbColor)
    end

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
    self.tvLen=#cfg.changeList
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(640,tvHeight), nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.tv:setAnchorPoint(ccp(0, 0))
    self.tv:setPosition(0, 10)
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv)

    self:updateUI()
end

function acPfzmTab2:eventHandler(handler, fn, idx, cel)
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

function acPfzmTab2:initCell(cell,idx)
    local vo=acPfzmVoApi:getAcVo()
    local cfg=vo.acCfg
    local info=acPfzmVoApi:getShopList()[idx+1]
    local item=FormatItem(info.r)[1]
    local costItem=FormatItem(info.cost)[1]
    
    local cellW=630
    local cellH=self.tvH
    local backSprie
    local lbColor = G_ColorWhite
    if vo and vo.appear and vo.appear >= 1 then
        backSprie = CCSprite:createWithSpriteFrameName("ac_pfzm_v"..vo.appear.."_tab2_cellBkg.png")
      
        backSprie:setContentSize(CCSizeMake(cellW, cellH))
    else
        backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("common_cellBkg.png", CCRect(12, 12, 96, 96), function () end)
        backSprie:setContentSize(CCSizeMake(cellW, cellH))
    end
    backSprie:setAnchorPoint(ccp(0.5, 0))
    backSprie:setPosition(G_VisibleSizeWidth*0.5,3)
    cell:addChild(backSprie)

    local function checkTvScroll()
        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            return true
        else
            return false
        end
    end
    local icon,iconScale=G_getItemIcon(item,90,true,self.layerNum,checkTvScroll,nil,nil,nil,nil,true,90)
    icon:setTouchPriority(-(self.layerNum-1)*20-2)
    icon:setAnchorPoint(ccp(0.5,0.5))
    icon:setPosition(60,backSprie:getContentSize().height - 60)
    backSprie:addChild(icon)
    
    local nameLb=GetTTFLabel(item.name,G_getLS(22,18))
    nameLb:setAnchorPoint(ccp(0,1))
    nameLb:setPosition(120,cellH-20)
    backSprie:addChild(nameLb)
    local num = vo.exc[info.index] or 0
    local lastNum=info.limit-num
    local lastLb=GetTTFLabel(getlocal("ac_allianceshare_lab11",{lastNum,info.limit}),G_getLS(22,18))
    lastLb:setAnchorPoint(ccp(0,0))
    lastLb:setPosition(120,70)
    backSprie:addChild(lastLb)
    
    local pic1,pic2,pic3 = "ac_pfzm_0.png","ac_pfzm_selectBg.png","ac_pfzm_selected.png"

    icon:setPosition(60,backSprie:getContentSize().height - 55)

    if vo and vo.appear and vo.appear == 3 then
        icon:setPosition(60,backSprie:getContentSize().height - 70)
    end

    if lbColor then
        nameLb:setColor(lbColor)
    end

    local function touchGaojisp(a,b,idxs)
        local str= acPfzmVoApi:getCheckTb(info.index)
        local isV=false
        if str and str=="true" then
            isV=false
        else
            isV=true
        end   
        acPfzmVoApi:setCheckTb(info.index,isV) 
        self:updateUI()
    end

    local ssp1 = CCSprite:createWithSpriteFrameName(pic2)
    ssp1:setAnchorPoint(ccp(0,0))
    ssp1:setPosition(5,5)
    ssp1:setScale(1.2)
    backSprie:addChild(ssp1)

    local ssp2 = LuaCCSprite:createWithSpriteFrameName(pic3,touchGaojisp)
    ssp2:setAnchorPoint(ccp(0,0))
    ssp2:setPosition(5,5)
    ssp2:setTag(idx+1)
    ssp2:setScale(1.2)
    ssp2:setTouchPriority(-(self.layerNum-1)*20-2)
    backSprie:addChild(ssp2)

    local str= acPfzmVoApi:getCheckTb(info.index)
    if str and str=="true" then
        ssp2:setVisible(true)
    else
        ssp2:setVisible(false)
    end

    local slb=GetTTFLabel(getlocal("ac_pfzm_lb5"),G_getLS(22,18))
    slb:setAnchorPoint(ccp(0,0.5))
    slb:setPosition(ssp1:getPositionX()+G_getW(ssp1)+20, ssp1:getPositionY()+G_getH(ssp1)*1.2/2)
    backSprie:addChild(slb)

    local bagNum=bagVoApi:getItemNumId(costItem.id)

    local function buyFun()
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.pfzm then
                acPfzmVoApi:updateData(sData.data.pfzm)

                bagVoApi:useItemNumId(costItem.id,costItem.num*self.buyNum)
                G_dadian2("ac_pfzm_ex_"..info.index,self.buyNum)

                FormatItem2(sData.data.pfzm.r,true,true)
                self:updateUI()
            end
        end
        local function sureFun(buyNum)
            self.buyNum=buyNum
            socketHelper:pfzm_exchange(info.index,buyNum,realSwitchSubTab)
        end

        -- local td = acPfzmBuyDialog:new()
        local canBuyNum=math.floor(bagNum/costItem.num)
        local maxNum=math.min(canBuyNum,lastNum)
        -- td:init(self.layerNum+1,sureFun,1,maxNum,costItem.num,2)


        local shopProp = {costItem} -- 兑换道具
        local costItemNumTb = {costItem.num} -- 价格
        local getProp = info.r
    
        G_showPropExchangeSD(self.layerNum+1,getProp,shopProp,costItemNumTb,{callback=sureFun,maxNum=maxNum,btnLable="code_gift",isChristmas=(vo.version==7 or vo.version==8)})
    end
    local btnPic,btnPicDown = "newUI_btn6.png","newUI_btn6.png"
    local btnScale = 1
    local btnY = 60
    if lbColor then
        slb:setColor(lbColor)
    end

    buyItem=GetButtonItem(btnPic,btnPicDown,btnPicDown,buyFun,nil,getlocal("activity_loversDay_tab2"),22, 11)
    buyItem:setAnchorPoint(ccp(0.5,0))
    buyItem:setScale(btnScale)
    local buyMenu=CCMenu:createWithItem(buyItem)
    buyMenu:setPosition(cellW - buyItem:getContentSize().width * btnScale * 0.5 -10,btnY)
    buyMenu:setTouchPriority(-(self.layerNum-1)*20-2)
    backSprie:addChild(buyMenu)

    if lastNum<1 or bagNum<costItem.num then
        buyItem:setEnabled(false)
    else
        buyItem:setEnabled(true)
    end

    local goldIconAddH=22
    local goldIcon1 = CCSprite:createWithSpriteFrameName(costItem.pic)
    goldIcon1:setAnchorPoint(ccp(0,0.5))
    goldIcon1:setScale(0.5)
    goldIcon1:setPosition(buyItem:getContentSize().width * 0.5+10,buyItem:getContentSize().height +goldIconAddH)
    buyItem:addChild(goldIcon1)

    local costLb1 = GetTTFLabel(costItem.num, 22)
    costLb1:setAnchorPoint(ccp(1,0.5))
    costLb1:setPosition(ccp(buyItem:getContentSize().width * 0.5,goldIcon1:getPositionY()))
    buyItem:addChild(costLb1)
    self.costLb1=costLb1
end

function acPfzmTab2:updateUI()
    local vo = acPfzmVoApi:getAcVo()
    local cfg = vo.acCfg
    
    local recordPoint=self.tv:getRecordPoint()
    self.tv:reloadData()
    self.tv:recoverToRecordPoint(recordPoint)

    self:refreshCoinInfo()
end

function acPfzmTab2:refreshCoinInfo()
    local costItem=acPfzmVoApi:getFuncPropItem()
    local bagNum=bagVoApi:getItemNumId(costItem.id)

    local wanNengZhangItem=acPfzmVoApi:getCommonPropItem()
    local wanNengZhangNum=bagVoApi:getItemNumId(wanNengZhangItem.id)

    local iconHeight = 40

    if self.wanNengZhangIcon == nil then
        self.wanNengZhangIcon = CCSprite:createWithSpriteFrameName(wanNengZhangItem.pic)
        self.wanNengZhangIcon:setAnchorPoint(ccp(0,0));
        self.wanNengZhangIcon:setScale(iconHeight/self.wanNengZhangIcon:getContentSize().height)
        self.wanNengZhangIcon:setPosition(G_VisibleSizeWidth-125, 0)
        self.bkg:addChild(self.wanNengZhangIcon, 2)

        local function clickResSpHandler1()
            propInfoDialog:create(sceneGame,wanNengZhangItem,self.layerNum+1,nil,nil,nil,nil,nil,nil,true)
        end
        local touchSp1 = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,1,1),clickResSpHandler1)
        touchSp1:setContentSize(CCSizeMake(G_getW(self.wanNengZhangIcon,true), G_getH(self.wanNengZhangIcon,true)))
        touchSp1:setAnchorPoint(ccp(0,0))
        touchSp1:setPosition(self.wanNengZhangIcon:getPositionX(), self.wanNengZhangIcon:getPositionY())
        touchSp1:setTouchPriority(-(self.layerNum-1)*20-6)
        touchSp1:setOpacity(0)
        self.bkg:addChild(touchSp1,1)
    end

    if self.wanNengNumLb == nil then
        self.wanNengNumLb = GetTTFLabel(wanNengZhangNum,20)
        self.wanNengNumLb:setAnchorPoint(ccp(0,0.5))
        self.wanNengNumLb:setPosition(self.wanNengZhangIcon:getPositionX()+self.wanNengZhangIcon:getContentSize().width*self.wanNengZhangIcon:getScale(), self.wanNengZhangIcon:getPositionY()+self.wanNengZhangIcon:getContentSize().height*self.wanNengZhangIcon:getScale()/2)
        self.bkg:addChild(self.wanNengNumLb, 2)
    else
        self.wanNengNumLb:setString(wanNengZhangNum)
    end

    if self.hasIcon == nil then
        self.hasIcon = CCSprite:createWithSpriteFrameName(costItem.pic);
        self.hasIcon:setAnchorPoint(ccp(0,0));
        self.hasIcon:setScale(iconHeight/self.hasIcon:getContentSize().height)
        self.hasIcon:setPosition(self.wanNengZhangIcon:getPositionX() - 90, G_getPy(self.wanNengZhangIcon))
        self.bkg:addChild(self.hasIcon, 2)

        local function clickResSpHandler()
            propInfoDialog:create(sceneGame,costItem,self.layerNum+1,nil,nil,nil,nil,nil,nil,true)
        end
        local touchSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,1,1),clickResSpHandler)
        touchSp:setContentSize(CCSizeMake(G_getW(self.hasIcon,true), G_getH(self.hasIcon,true)))
        touchSp:setAnchorPoint(ccp(0,0))
        touchSp:setPosition(self.hasIcon:getPositionX(), self.hasIcon:getPositionY())
        touchSp:setTouchPriority(-(self.layerNum-1)*20-6)
        touchSp:setOpacity(0)
        self.bkg:addChild(touchSp,1)
    end

    if self.hasLb == nil then
        self.hasLb = GetTTFLabel(bagNum,20)
        self.hasLb:setAnchorPoint(ccp(0,0.5))
        self.hasLb:setPosition(self.hasIcon:getPositionX()+self.hasIcon:getContentSize().width*self.hasIcon:getScale()+1, self.hasIcon:getPositionY()+self.hasIcon:getContentSize().height*self.hasIcon:getScale()/2)
        self.bkg:addChild(self.hasLb, 2)
    else
        self.hasLb:setString(bagNum)
    end
end

function acPfzmTab2:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
end
