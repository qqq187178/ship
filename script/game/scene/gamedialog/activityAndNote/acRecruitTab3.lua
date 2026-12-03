acRecruitTab3=commonDialog:new()

function acRecruitTab3:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end 

function acRecruitTab3:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function acRecruitTab3:initTableView()
    local vo = acRecruitVoApi:getAcVo()
    local bkgW=640
    local bkgH=206
    
    local backSprite = G_addSp_noPlist(self.bgLayer, acRecruitVoApi:getBkgPic(), ccp(G_VisibleSizeWidth*0.5, G_VisibleSizeHeight - 160), {anchorCcp=ccp(0.5,1)})
    -- G_addAcTime(backSprite, vo.st, vo.et, ccp(bkgW*0.5,bkgH-2), {anchorCcp=ccp(0.5,1), type=1})
    -- G_addInfoBtn(backSprite, self.layerNum, ccp(bkgW - 45, bkgH - 30), 3, "recruit_tab3", {paramTb={{},{},{}}})
    -- G_addLabelView(backSprite, self.layerNum, ccp(160,60), CCSizeMake(390, 120), getlocal("ac_pfzm_desc"), {fontsize=18})
    self.bkg=backSprite

    local hasLb = GetTTFLabel("",G_getLS(25,20))
    hasLb:setAnchorPoint(ccp(0,0.5))
    hasLb:setPosition(460, 20)
    backSprite:addChild(hasLb)
    self.hasLb=hasLb

    local cfg=vo.acCfg
    self.tvLen=#cfg.shopList
    self.tvH=160
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(640,G_VisibleSizeHeight-400), nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.tv:setAnchorPoint(ccp(0, 0))
    self.tv:setPosition(0, 30)
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv)

    self:updateUI()
end

function acRecruitTab3:eventHandler(handler, fn, idx, cel)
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

function acRecruitTab3:initCell(cell,idx)
    local vo=acRecruitVoApi:getAcVo()
    local cfg=vo.acCfg
    local info=acRecruitVoApi:getShopList()[idx+1]
    local item=FormatItem(info.r,true,true)[1]
    local hasNum=vo.jf
    local costNum=info.cost
    
    local cellW=620
    local cellH=self.tvH
    local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("ac_common_infoBkg1.png", CCRect(10, 10, 1, 1), function () end)
    backSprie:setContentSize(CCSizeMake(cellW, cellH))
    backSprie:setAnchorPoint(ccp(0.5, 0))
    backSprie:setPosition(G_VisibleSizeWidth*0.5,0)
    cell:addChild(backSprie)

    local function checkTvScroll()
        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            return true
        else
            return false
        end
    end
    local icon,iconScale=G_getItemIcon(item,iconW,true,self.layerNum,checkTvScroll,nil,nil,nil,nil,true)
    icon:setTouchPriority(-(self.layerNum-1)*20-2)
    icon:setAnchorPoint(ccp(0,0))
    icon:setPosition(10,50)
    backSprie:addChild(icon)

    if item.key=="p4791" then
        local tickIconBG=icon:getChildByTag(1501)
        -- if tickIconBG then
        --     tickIconBG:setVisible(false)
        -- end
        tickIconBG:setScale(1.75)
        icon:setScale(0.6)
    end
    -- local numLb=GetTTFLabel("x"..FormatNumber(item.num),20)
    -- numLb:setAnchorPoint(ccp(1,0))
    -- numLb:setScale(1/iconScale*0.5)
    -- numLb:setPosition(icon:getContentSize().width-5,5)
    -- icon:addChild(numLb)

    local nameLb=GetTTFLabel(item.name,G_getLS(25,18))
    nameLb:setAnchorPoint(ccp(0,1))
    nameLb:setPosition(120,cellH-20)
    backSprie:addChild(nameLb)

    local lastNum=info.limit-vo.exc[info.index]
    local lastLb=GetTTFLabel(getlocal("ac_allianceshare_lab11",{lastNum,info.limit}),G_getLS(25,18))
    lastLb:setAnchorPoint(ccp(0,0))
    lastLb:setPosition(120,70)
    backSprie:addChild(lastLb)

    local bkgxx = CCSprite:createWithSpriteFrameName("ac_pfzm_0.png")
    bkgxx:setAnchorPoint(ccp(0,0))
    bkgxx:setPosition(5,5)
    backSprie:addChild(bkgxx)

    local function touchGaojisp(a,b,idxs)
        local str= acRecruitVoApi:getCheckTb(info.index)
        local isV=false
        if str and str=="true" then
            isV=false
        else
            isV=true
        end   
        acRecruitVoApi:setCheckTb(info.index,isV) 
        self:updateUI()
    end

    local ssp1 = CCSprite:createWithSpriteFrameName("ac_pfzm_4.png")
    ssp1:setAnchorPoint(ccp(0,0))
    ssp1:setPosition(5,5)
    ssp1:setScale(1.2)
    backSprie:addChild(ssp1)

    local ssp2 = LuaCCSprite:createWithSpriteFrameName("ac_pfzm_3.png",touchGaojisp)
    ssp2:setAnchorPoint(ccp(0,0))
    ssp2:setPosition(5,5)
    ssp2:setTag(idx+1)
    ssp2:setScale(1.2)
    ssp2:setTouchPriority(-(self.layerNum-1)*20-2)
    backSprie:addChild(ssp2)

    local str= acRecruitVoApi:getCheckTb(info.index)
    if str and str=="true" then
        ssp2:setVisible(true)
    else
        ssp2:setVisible(false)
    end

    local slb=GetTTFLabel(getlocal("ac_pfzm_lb5"),G_getLS(22,18))
    slb:setAnchorPoint(ccp(0,0))
    slb:setPosition(40,6)
    backSprie:addChild(slb)

    local function buyFun()
        local function getRewardCallback(fn, serverdata)
            local ret, sData = base:checkServerData(serverdata)
            if ret == true then
                local acVo = dailyActivityVoApi:getActivityVo("recruit")
                acVo:updateSpecialData(sData.data.recruit)

                FormatItem2(sData.data.recruit.r, true, true)

                self:updateUI()
            end
        end
        -- local function sureFun(buyNum)
        --     self.buyNum=buyNum
            socketHelper:recruit_shop(info.index,1,getRewardCallback)
        -- end

        -- local td = acPfzmBuyDialog:new()
        -- local canBuyNum=math.floor(hasNum/costNum)
        -- local maxNum=math.min(canBuyNum,lastNum)
        -- td:init(self.layerNum+1,sureFun,1,maxNum,costNum,2)
    end
    local buyItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",buyFun,nil,getlocal("activity_loversDay_tab2"),G_getLS(22,18))
    buyItem:setAnchorPoint(ccp(1,0))
    buyItem:setScale(0.8)
    local buyMenu=CCMenu:createWithItem(buyItem)
    buyMenu:setPosition(cellW-10,20)
    buyMenu:setTouchPriority(-(self.layerNum-1)*20-2)
    backSprie:addChild(buyMenu)

    if lastNum<1 or hasNum<costNum then
        buyItem:setEnabled(false)
    else
        buyItem:setEnabled(true)
    end

    local goldIconAddH=18
    local goldIcon1 = CCSprite:createWithSpriteFrameName("ac_recruit_icon.png")
    goldIcon1:setAnchorPoint(ccp(0,0.5))
    goldIcon1:setScale(0.5)
    goldIcon1:setPosition(buyItem:getContentSize().width/2+10,buyItem:getContentSize().height+goldIconAddH)
    buyItem:addChild(goldIcon1)

    local costLb1 = GetTTFLabel(costNum, 25)
    costLb1:setAnchorPoint(ccp(1,0.5))
    costLb1:setPosition(ccp(buyItem:getContentSize().width/2,buyItem:getContentSize().height+goldIconAddH))
    buyItem:addChild(costLb1)
    self.costLb1=costLb1
    
end

function acRecruitTab3:updateUI()
    local vo = acRecruitVoApi:getAcVo()
    local cfg = vo.acCfg
    
    local recordPoint=self.tv:getRecordPoint()
    self.tv:reloadData()
    self.tv:recoverToRecordPoint(recordPoint)
    
    self.hasLb:setString(getlocal("ac_pfzm_lb1",{vo.jf}))

    if self.hasIcon==nil then
        self.hasIcon = CCSprite:createWithSpriteFrameName("ac_recruit_icon.png");
        self.hasIcon:setAnchorPoint(ccp(0,0.5));
        self.hasIcon:setScale(0.5)
        self.bkg:addChild(self.hasIcon)
    end
    self.hasIcon:setPosition(self.hasLb:getPositionX()+self.hasLb:getContentSize().width,self.hasLb:getPositionY())
end