acHlddpTab2 = commonDialog:new()

function acHlddpTab2:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    return nc
end

function acHlddpTab2:init(layerNum, parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent
    
    self:initTableView()
    return self.bgLayer
end

function acHlddpTab2:initTableView()
    local vo = acHlddpVoApi:getAcVo()

    local bkgW=640
    local bkgH=154
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888) 
    local backSprite
    if vo.version == 1 then
        backSprite = CCSprite:create("public/acZyscTitleBkg.jpg")
    elseif vo.version == 2 then
        backSprite = CCSprite:create("public/ac_hlddp_banner_v2.jpg")
    end
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    backSprite:setAnchorPoint(ccp(0.5,1))
    backSprite:setPosition(G_VisibleSizeWidth*0.5, G_VisibleSizeHeight - 160)
    self.bgLayer:addChild(backSprite)
    
    local acVo = acHlddpVoApi:getAcVo()
    local timeStr = activityVoApi:getActivityTimeStr(acVo.st, acVo.acEt)
    local messageLabel = GetTTFLabel(timeStr, G_t21)
    messageLabel:setAnchorPoint(ccp(0.5, 1))
    messageLabel:setPosition(bkgW*0.5,bkgH-2)
    backSprite:addChild(messageLabel)
    if vo.version == 2 then
        messageLabel:setColor(ccc3(255, 255, 255))
        messageLabel:setPositionY(messageLabel:getPositionY() - 5)
    end
    
    local desTv, desLabel = G_LabelTableView(CCSizeMake(450, 80), getlocal("ac_hlddp_tab2_desc"), G_t5, kCCTextAlignmentLeft)
    backSprite:addChild(desTv)
    desTv:setPosition(110,28)
    desTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    desTv:setMaxDisToBottomOrTop(100)
    desLabel:setFontSize(20)
    if vo.version == 2 then
        desLabel:setColor(ccc3(86, 19, 16))
        desTv:setPositionY(desTv:getPositionY() - 20)
    end
    if vo.version == 1 then
        local function touch(tag,object)
            local sd=smallDialog:new()
            local tabStr={self.tabStr,"\n",getlocal("ac_hlddp_tab2_info3"),"\n",getlocal("ac_hlddp_tab2_info2"),"\n",getlocal("ac_hlddp_tab2_info1")}
            local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,nil,nil,nil,true)
            sceneGame:addChild(dialogLayer,self.layerNum+1)
            dialogLayer:setPosition(ccp(0,0))
        end
        local menuItemDesc=GetButtonItem("ac_common_info.png","ac_common_info_down.png","ac_common_info_down.png",touch,nil,nil,0)
        menuItemDesc:setAnchorPoint(ccp(0.5,0.5))
        local menuDesc=CCMenu:createWithItem(menuItemDesc)
        menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
        menuDesc:setPosition(ccp(bkgW - 45, bkgH - 30))
        backSprite:addChild(menuDesc,1) 
    elseif vo.version == 2 then       
        G_addInfoBtn(backSprite, self.layerNum, ccp(G_getW(backSprite) - 25, G_getH(backSprite) - 35), 3, "ac_hlddp_tab2_info", {childNum=2, anchorCcp=ccp(1, 0.5), paramTb={}})
    end

    self.tvH=260
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(640,self.tvH), nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    -- self.tv:setAnchorPoint(ccp(0, 0))
    self.tv:setPosition(ccp(0, G_VisibleSizeHeight-320-self.tvH))
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv)

    self.cell2=50
    self.tvH2=self.cell2*12
    local function callBack2(...)
        return self:eventHandler2(...)
    end
    local hd2 = LuaEventHandler:createHandler(callBack2)
    self.tv2 = LuaCCTableView:createWithEventHandler(hd2, CCSizeMake(640,G_VisibleSizeHeight-320-self.tvH-35), nil)
    self.tv2:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    -- self.tv2:setAnchorPoint(ccp(0, 0))
    self.tv2:setPosition(ccp(0, 30))
    self.tv2:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv2)
end

function acHlddpTab2:eventHandler(handler, fn, idx, cel)
    if fn == "numberOfCellsInTableView" then
        return 1
    elseif fn == "tableCellSizeForIndex" then
        return CCSizeMake(640, self.tvH)
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()
        local vo=acHlddpVoApi:getAcVo()
        local cellW=620
        local cellH=self.tvH

        local bgname = "ac_common_infoBkg1.png"
        if vo.version == 2 then
            bgname = "ac_hlddp_v2_falsebanne.png"
        end
        local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName(bgname, CCRect(10, 10, 1, 1), function () end)
        backSprie:setContentSize(CCSizeMake(cellW, cellH))
        backSprie:setAnchorPoint(ccp(0.5, 0))
        backSprie:setPosition(G_VisibleSizeWidth*0.5,0)
        -- backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
        cell:addChild(backSprie)

        local titlebgstr = "ac_double112018_bkg3.png"
        if vo.version == 2 then
            titlebgstr = "ac_hlddp_falsebanner_top.png"
        end
        local titleBkg = LuaCCSprite:createWithSpriteFrameName(titlebgstr,function()end)
        titleBkg:setAnchorPoint(ccp(0.5,1))
        titleBkg:setPosition(cellW*0.5,cellH)
        backSprie:addChild(titleBkg,10)

        local titleLb = GetTTFLabelWrap(getlocal("ac_hlddp_lb1"),G_getLS(25,16),CCSizeMake(200,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        titleLb:setAnchorPoint(ccp(0.5,0.5))
        titleLb:setPosition(titleBkg:getContentSize().width*0.5,titleBkg:getContentSize().height*0.5)
        titleLb:setColor(ccc3(101,227,254))
        titleBkg:addChild(titleLb)
        if vo.version == 2 then
            titleLb:setColor(ccc3(255,255,255))
        end

        local function clickLogHandler()
            local function getReportLogCallback(fn, data)
                local ret, sData = base:checkServerData(data)
                if ret == true then
                    if sData.data.report == nil or #sData.data.report == 0 then
                        smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("ac_bjbz_no_history"), 30)
                        do return end
                    end
                    
                    local record = {}
                    if sData.data.report then
                        for k, v in pairs(sData.data.report) do
                            desc = getlocal("ac_hlddp_lb3",{v[2]})
                            reward = {}
                            -- print("v[4].....",v[4])
                            -- G_dayin(v[4])
                            -- print("FormatItem(v[4]).....")
                            -- G_dayin(FormatItem(v[4]))
                            table.insert(reward,FormatItem(v[4][1])[1])
                            local colorTb = {nil, G_ColorYellowPro, nil}
                            table.insert(record, {award = reward, time = v[1], desc = desc, colorTb = colorTb})
                        end
                    end
                    local function sortFunc(a, b)
                        if a and b and a.time and b.time then
                            return tonumber(a.time) > tonumber(b.time)
                        end
                    end
                    table.sort(record, sortFunc)
                    local recordCount = SizeOfTable(record)
                    if recordCount == 0 then
                        smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("ac_bjbz_no_history"), 30)
                        do return end
                    end
                    local function confirmHandler()
                    end
                    require "luascript/script/game/scene/gamedialog/activityAndNote/acMingjiangpeiyangSmallDialog"
                    acMingjiangpeiyangSmallDialog:showRewardsRecordDialog("TankInforPanel.png", CCSizeMake(550, G_VisibleSizeHeight - 300), CCRect(130, 50, 1, 1), getlocal("activity_customLottery_RewardRecode"), record, false, self.layerNum + 1, confirmHandler, true, 10)
                end
            end
            socketHelper:hlddp_getReportLog(2,getReportLogCallback)
        end
        local logbthstr = "acSdrl_log_btn1.png"
        if vo.version == 2 then
            logbthstr = "acSdrl_log_btn2.png"
        end
        local logSp = LuaCCSprite:createWithSpriteFrameName(logbthstr, clickLogHandler)
        logSp:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
        logSp:setScale(50 / logSp:getContentSize().width)
        logSp:setAnchorPoint(ccp(1, 0.5))
        logSp:setPosition(G_VisibleSizeWidth - 15, cellH-26)
        cell:addChild(logSp)

        -------------------------------------------
        
        local function showSmallDialog()
            local function callBack(type,id)
                self.sLeftId=id
                self.sLeftType=type
                -- self.sRightId=nil
                -- self.sRightType=nil
                self:updateUI()
            end
            local sd=acHlddpSelectDialog:new()
            local allNumList=acHlddpVoApi:getNumLIst(self.sRightId,self.sRightType)
            sd:init(allNumList,self.layerNum+1,callBack)
        end
        local addbgsp = "Icon_BG.png"
        if vo.version == 2 then
            addbgsp = "iconBg_purple.png" 
        end
        local leftIconBg = LuaCCSprite:createWithSpriteFrameName(addbgsp, showSmallDialog)
        leftIconBg:setAnchorPoint(ccp(0.5,1))
        leftIconBg:setScale(120 / leftIconBg:getContentSize().width)
        leftIconBg:setPosition(ccp(190, cellH-titleBkg:getContentSize().height-15))
        leftIconBg:setTouchPriority(-(self.layerNum - 1) * 20 - 2);
        backSprie:addChild(leftIconBg)

        local leftCenterX=leftIconBg:getContentSize().width*0.5
        local leftCenterY=leftIconBg:getContentSize().height*0.5
        if self.sLeftId then
            local leftBoatSp = acHlddpVoApi:getSpByNum(self.sLeftId,function()end,self.sLeftType)
            leftBoatSp:setAnchorPoint(ccp(0.5,0.5))
            leftBoatSp:setPosition(leftCenterX,leftCenterY)
            leftIconBg:addChild(leftBoatSp)
        else
            local plusspstr = "acCleanmirror_plus.png"
            if vo.version == 2 then
                plusspstr = "acCleanmirror_plus_v2.png"
            end
            local plusSp = CCSprite:createWithSpriteFrameName(plusspstr)
            plusSp:setPosition(ccp(leftCenterX,leftCenterY))
            plusSp:setAnchorPoint(ccp(0.5,0.5))
            leftIconBg:addChild(plusSp)
        end

        -----------------------------------------

        local function changeRightIcon()
            local function callBack(type,id)
                self.sRightId=id
                self.sRightType=type
                self:updateUI()
            end
            local sd=acHlddpSelectDialog:new()
            local allNumList=acHlddpVoApi:getNumLIst(self.sLeftId,self.sLeftType)
            sd:init(allNumList,self.layerNum+1,callBack)
        end
        local addbgsp = "Icon_BG.png"
        if vo.version == 2 then
            addbgsp = "iconBg_purple.png" 
        end
        local rightIconBg = LuaCCSprite:createWithSpriteFrameName(addbgsp, changeRightIcon)
        rightIconBg:setScale(120 / rightIconBg:getContentSize().width)
        rightIconBg:setAnchorPoint(ccp(0.5,1))
        rightIconBg:setPosition(ccp(cellW-leftIconBg:getPositionX(), leftIconBg:getPositionY()))
        rightIconBg:setTouchPriority(-(self.layerNum - 1) * 20 - 2);
        backSprie:addChild(rightIconBg)

        local rightCenterX=rightIconBg:getContentSize().width*0.5
        local rightCenterY=rightIconBg:getContentSize().height*0.5
        if self.sRightId then
            local leftBoatSp = acHlddpVoApi:getSpByNum(self.sRightId,function()end,self.sRightType)
            leftBoatSp:setAnchorPoint(ccp(0.5,0.5))
            leftBoatSp:setPosition(leftCenterX,leftCenterY)
            rightIconBg:addChild(leftBoatSp)
        else
            local plusspstr = "acCleanmirror_plus.png"
            if vo.version == 2 then
                plusspstr = "acCleanmirror_plus_v2.png"
            end
            local plusSp = CCSprite:createWithSpriteFrameName(plusspstr)
            plusSp:setPosition(ccp(leftCenterX,leftCenterY))
            plusSp:setAnchorPoint(ccp(0.5,0.5))
            rightIconBg:addChild(plusSp)
        end

        -------------------------------------------------

        local function clkFun()
            local function exchageFun(exchageNum)
                local function realSwitchSubTab(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true and sData.data.hlddp then
                        acHlddpVoApi:updateData(sData.data.hlddp)

                        G_dadian2("ac_hlddp_"..self.sLeftType.."_"..self.sRightType,exchageNum)

                        FormatItem2(sData.data.hlddp.r,true,true)
                        self.sLeftId=nil
                        self.sRightId=nil
                        self:updateUI()
                    end
                end
                socketHelper:hlddp_exchange(self.sLeftType+1,self.sRightType+1,self.sLeftId,self.sRightId,exchageNum,realSwitchSubTab)
            end

            local td = acHlddpExchangeDialog:new()
            td:init(self.layerNum+1,exchageFun,self.sLeftId,self.sRightId,self.sLeftType,self.sRightType)
        end

        local btnItem2=GetButtonItem("ac_hlddp_btn_yn.png", "ac_hlddp_btn_yn.png", "ac_hlddp_btn_yn.png",clkFun,2,getlocal("activity_loversDay_tab2"),25)
        btnItem2:setAnchorPoint(ccp(0.5,0))
        self.exchangeBtn=btnItem2
        local btn2=CCMenu:createWithItem(btnItem2);
        btn2:setTouchPriority(-(self.layerNum-1)*20-2);
        btn2:setPosition(ccp(G_VisibleSizeWidth*0.5,10))
        backSprie:addChild(btn2)
        
        
        return cell
    elseif fn == "ccTouchBegan" then
        self.isMoved = false
        return true
    elseif fn == "ccTouchMoved" then
        self.isMoved = true
    elseif fn == "ccTouchEnded" then
    end
end

function acHlddpTab2:eventHandler2(handler, fn, idx, cel)
    if fn == "numberOfCellsInTableView" then
        return 1
    elseif fn == "tableCellSizeForIndex" then
        return CCSizeMake(640, self.tvH2)
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()
        local vo=acHlddpVoApi:getAcVo()
        local backSprie 
        backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("ac_common_infoBkg1.png", CCRect(10, 10, 1, 1), function () end)
        backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth, self.tvH2))
        backSprie:setPosition(ccp(0, 0))
        backSprie:setAnchorPoint(ccp(0, 0))
        backSprie:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
        cell:addChild(backSprie)
        backSprie:setOpacity(0)

        local titlebgstr = "acDjjy_list_title1.png"
        if vo.version == 2 then
            titlebgstr = "ac_hlddp_tab2_titlebg.png"
        end
        local titleBg = CCSprite:createWithSpriteFrameName(titlebgstr)
        titleBg:setAnchorPoint(ccp(0, 1))
        titleBg:setPosition(10, self.tvH2 - 5)
        backSprie:addChild(titleBg)

        local descLb = GetTTFLabel(getlocal("ac_hlddp_lb2"), G_getLS(22,16))
        descLb:setAnchorPoint(ccp(0, 0.5))
        descLb:setPosition(20, titleBg:getContentSize().height*0.5)
        titleBg:addChild(descLb)

        local cfg=vo.changeList
        for i=1,10 do
            local leftSp=self:getRDCell(cfg[i],2,4)
            leftSp:setAnchorPoint(ccp(0,0))
            leftSp:setPosition(20,self.tvH2-titleBg:getContentSize().height-i*self.cell2-10)
            cell:addChild(leftSp)

            local rightSp=self:getRDCell(cfg[i+10],3,5)
            rightSp:setAnchorPoint(ccp(1,0))
            rightSp:setPosition(G_VisibleSizeWidth-20,leftSp:getPositionY())
            cell:addChild(rightSp)
        end
        local otherSp=self:getRDCell(cfg[21],2,3)
        otherSp:setAnchorPoint(ccp(0,0))
        otherSp:setPosition(20,self.tvH2-11*self.cell2-titleBg:getContentSize().height-10)
        cell:addChild(otherSp)
        
        return cell
    elseif fn == "ccTouchBegan" then
        self.isMoved = false
        return true
    elseif fn == "ccTouchMoved" then
        self.isMoved = true
    elseif fn == "ccTouchEnded" then
    end
end

function acHlddpTab2:getRDCell(cfg,type,type2)
    local bkg = LuaCCScale9Sprite:createWithSpriteFrameName("ac_common_infoBkg1.png", CCRect(10, 10, 1, 1), function () end)
    bkg:setContentSize(CCSizeMake(300, self.cell2))
    bkg:setOpacity(0)
    local centerY=bkg:getContentSize().height*0.5
    local scale=0.5

    local sp1 = acHlddpVoApi:getSpByNum(cfg.num1,function()end,type)
    sp1:setAnchorPoint(ccp(0,0.5))
    sp1:setPosition(0,centerY)
    sp1:setScale(scale)
    bkg:addChild(sp1)

    local plusLb = GetTTFLabel("+", 25)
    plusLb:setAnchorPoint(ccp(0, 0.5))
    plusLb:setPosition(sp1:getPositionX()+sp1:getContentSize().height*scale+5, centerY)
    bkg:addChild(plusLb)

    local num2
    if cfg.num2 then
        num2=cfg.num2
    else
        num2="≥"..cfg.num1
    end
    local sp2 = acHlddpVoApi:getSpByNum(num2,function()end,type2)
    sp2:setAnchorPoint(ccp(0,0.5))
    sp2:setScale(scale)
    sp2:setPosition(plusLb:getPositionX()+plusLb:getContentSize().height*scale+5,centerY)
    bkg:addChild(sp2)

    local dengLb = GetTTFLabel("=", 25)
    dengLb:setAnchorPoint(ccp(0, 0.5))
    dengLb:setPosition(sp2:getPositionX()+sp2:getContentSize().height*scale+5, centerY)
    bkg:addChild(dengLb)

    local function showInfo()
        if cfg.type~=1 then
            local xxObj={}
            xxObj[cfg.rewardType]=1
            local rd={p={xxObj}}
            local reward=FormatItem(rd)[1]
            propInfoDialog:create(self.bgLayer,reward,self.layerNum+1)
        end
    end
    local iconStr= cfg.type==1 and "GoldImage.png" or propCfg[cfg.rewardType].icon
    local typSp = LuaCCSprite:createWithSpriteFrameName(iconStr, showInfo)
    typSp:setAnchorPoint(ccp(0,0.5))
    typSp:setScale(scale)
    typSp:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    typSp:setPosition(dengLb:getPositionX()+dengLb:getContentSize().height*scale+5,centerY)
    bkg:addChild(typSp)

    local num=cfg.rewardNum
    local numLb = GetTTFLabel("x"..num, 25)
    numLb:setAnchorPoint(ccp(0, 0.5))
    numLb:setPosition(typSp:getPositionX()+typSp:getContentSize().height*scale+5, centerY)
    bkg:addChild(numLb)

    return bkg
end

function acHlddpTab2:updateUI()
    local acVo = acHlddpVoApi:getAcVo()
    
    self.tv:reloadData()

    if self.sLeftType and self.sRightType then
        self.exchangeBtn:setEnabled(true)
    else
        self.exchangeBtn:setEnabled(false)
    end
end

function acHlddpTab2:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
end
