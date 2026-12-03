acHlddpTab1 = commonDialog:new()

function acHlddpTab1:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    return nc
end

function acHlddpTab1:init(layerNum, parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent
    
    self:initTableView()
    return self.bgLayer
end

function acHlddpTab1:initTableView()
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
    
    local desTv, desLabel = G_LabelTableView(CCSizeMake(450, 80), getlocal("ac_hlddp_tab1_desc"), G_t5, kCCTextAlignmentLeft)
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
            local tabStr={self.tabStr,"\n",getlocal("ac_hlddp_tab1_info3"),"\n",getlocal("ac_hlddp_tab1_info2"),"\n",getlocal("ac_hlddp_tab1_info1")}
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
        G_addInfoBtn(backSprite, self.layerNum, ccp(G_getW(backSprite) - 25, G_getH(backSprite) - 35), 3, "ac_hlddp_tab1_info", {childNum=2, anchorCcp=ccp(1, 0.5), paramTb={}})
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

    self.tvH2=160
    local function callBack2(...)
        return self:eventHandler2(...)
    end
    local hd2 = LuaEventHandler:createHandler(callBack2)
    self.tv2 = LuaCCTableView:createWithEventHandler(hd2, CCSizeMake(640,G_VisibleSizeHeight-320-self.tvH-35), nil)
    self.tv2:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    -- self.tv2:setAnchorPoint(ccp(0, 0))
    self.tv2:setPosition(ccp(20, 30))
    self.tv2:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv2)
end

function acHlddpTab1:eventHandler(handler, fn, idx, cel)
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

        local titlestr = "ac_hlddp_lb4"
        if vo.version == 2 then
            titlestr = "ac_hlddp_lb4_v2"
        end
        local titleLb = GetTTFLabelWrap(getlocal(titlestr),G_getLS(25,16),CCSizeMake(200,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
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
                            desc = getlocal("ac_hlddp_lb5")
                            if vo.version == 2 then
                                desc = getlocal("ac_hlddp_lb5_v2")
                            end
                            reward = {}
                            for m1, n1 in pairs(v[2]) do
                                local xxx
                                if SizeOfTable(n1[1])>0 then
                                    xxx=n1[1]
                                else
                                    xxx=n1[2]
                                end
                                -- print("v[2].......")
                                -- G_dayin(v[2])
                                -- print("n1.......")
                                -- G_dayin(n1)
                                -- print("n1[1].......")
                                -- G_dayin(n1[1])
                                -- print("n1[2]........")
                                -- G_dayin(n1[2])
                                -- print("xxx........")
                                -- G_dayin(xxx)
                                for m2, n2 in pairs(xxx) do
                                    local type=string.sub(m2,1,1)
                                    local nm=string.sub(m2,2)
                                    print("......",m2,nm,type)
                                    local xx,xx2=acHlddpVoApi:getSpByNum(nm,function()end,type=="a" and 0 or 1)
                                    local xxrd={name="",desc="",type="hlddp",num=n2,pic=xx2,key=nm,iconbg="Icon_BG.png"}
                                    table.insert(reward,xxrd)
                                end
                            end
                            G_dayin(reward)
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
            socketHelper:hlddp_getReportLog(1,getReportLogCallback)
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

        local scale=0.8
        for i=1,9 do
            local sp1 = acHlddpVoApi:getSpByNum(i,function()end,0)
            sp1:setAnchorPoint(ccp(0.5,0))
            sp1:setScale(scale)
            sp1:setPosition(50+(sp1:getContentSize().width*scale-15)*(i-1),cellH-titleBkg:getContentSize().height-sp1:getContentSize().height*scale-10)
            backSprie:addChild(sp1)

            local numLb1 = GetTTFLabel(vo.cred[i], 25)
            numLb1:setAnchorPoint(ccp(0.5, 1))
            numLb1:setPosition(sp1:getPositionX(), sp1:getPositionY()+8)
            backSprie:addChild(numLb1)

            local sp2 = acHlddpVoApi:getSpByNum(i,function()end,1)
            sp2:setAnchorPoint(ccp(0.5,0))
            sp2:setScale(scale)
            sp2:setPosition(sp1:getPositionX(),numLb1:getPositionY()-sp2:getContentSize().height)
            backSprie:addChild(sp2)

            local numLb2 = GetTTFLabel(vo.blue[i], 25)
            numLb2:setAnchorPoint(ccp(0.5, 1))
            numLb2:setPosition(sp2:getPositionX(), sp2:getPositionY()+8)
            backSprie:addChild(numLb2)
        end

        return cell
    elseif fn == "ccTouchBegan" then
        self.isMoved = false
        return true
    elseif fn == "ccTouchMoved" then
        self.isMoved = true
    elseif fn == "ccTouchEnded" then
    end
end

function acHlddpTab1:eventHandler2(handler, fn, idx, cel)
    if fn == "numberOfCellsInTableView" then
        return 3
    elseif fn == "tableCellSizeForIndex" then
        return CCSizeMake(640, self.tvH2)
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()

        local vo=acHlddpVoApi:getAcVo()
        local cfg={}
        local iconStr=vo.getType[idx+1]==1 and "achlddp_num_r_10.png" or "achlddp_num_b_10.png"
        if vo.version ==2 then
            iconStr=vo.getType[idx+1]==1 and "achlddp_num_r_v2_10.png" or "achlddp_num_b_10.png"  
        end
        local canDrawNum=0
        local drawEdNum=0
        local maxDrawNum=vo.limit[idx+1]
        local titleStr=""
        local taskType=""
        
        if idx==0 then
            canDrawNum=vo.canDrawNum
            drawEdNum=vo.cz-canDrawNum
            titleStr=getlocal("ac_hlddp_lb6")
            taskType="gb"
        elseif idx==1 then
            local curPro=(vo.xf-vo.times*vo.costNeed)%vo.costNeed
            drawEdNum=vo.times
            canDrawNum=math.min(math.floor((vo.xf-vo.times*vo.costNeed)/vo.costNeed), maxDrawNum-drawEdNum)
            titleStr=getlocal("ac_hlddp_lb7",{curPro,vo.costNeed})
            taskType="xf"
        else
            canDrawNum=vo.tk-vo.tkrd
            drawEdNum=vo.tk
            taskType=vo.taskList[vo.tkey].type
            titleStr=getlocal("activity_chunjiepansheng_" .. taskType .. "_title",{1,1}).." "..getlocal("ac_hlddp_lb9")
        end
        
        local backSprie 
        if vo.version ==1 then
            backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("acXyjl_list_bg.png", CCRect(2, 2, 34, 34), function () end)
            backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth - 20, self.tvH2))
            backSprie:setPosition(ccp(0, 128 / 2))
            backSprie:setAnchorPoint(ccp(0, 0.5))
            backSprie:setAnchorPoint(ccp(0, 0.5))
            backSprie:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
            cell:addChild(backSprie)
            backSprie:setOpacity(0)
            
            local itemBg = LuaCCScale9Sprite:createWithSpriteFrameName("acXyjl_list_bg.png", CCRect(2, 2, 34, 34), function () end)
            itemBg:setContentSize(CCSizeMake(G_VisibleSizeWidth - 40, self.tvH2 - 5))
            itemBg:setPosition(0, 0)
            itemBg:setAnchorPoint(ccp(0, 0))
            backSprie:addChild(itemBg)
            
            local titleBg = CCSprite:createWithSpriteFrameName("acDjjy_list_title1.png")
            titleBg:setPosition(0, self.tvH2 - 5)
            titleBg:setAnchorPoint(ccp(0, 1))
            backSprie:addChild(titleBg)
            
            local descLb = GetTTFLabelWrap(titleStr, G_t4, CCSizeMake(580, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop, "Helvetica-Bold")
            descLb:setPosition(20, titleBg:getContentSize().height*0.5)
            descLb:setAnchorPoint(ccp(0, 0.5))
            titleBg:addChild(descLb)
            -- descLb:setColor(ccc3(101, 227, 254))
        elseif vo.version == 2 then
            backSprie =  G_addSp(cell, ccp(0, 128 / 2), "ac_hlddp_task_cell_v2.png", {anchorCcp=ccp(0,0.5)})
            local descLb = GetTTFLabelWrap(titleStr, 20, CCSizeMake(580, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
            descLb:setPosition(20, backSprie:getContentSize().height - 15)
            descLb:setAnchorPoint(ccp(0, 0.5))
            backSprie:addChild(descLb)
        end
        
        local icon = LuaCCSprite:createWithSpriteFrameName(iconStr, function()end)
        icon:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
        icon:setAnchorPoint(ccp(0, 0.5))
        icon:setPosition(ccp(15, 50))
        icon:setScale(1.2)
        backSprie:addChild(icon)
        
        local btnStr, btnType
        local isGet = user
        btnType = 1 --1前往 2可领取 3已领取
        btnStr = getlocal("activity_heartOfIron_goto")
        if canDrawNum>0 then -- 可领取且未领取
            btnStr = getlocal("ac_allianceshare_lab4",{canDrawNum})
            btnType = 2
        elseif drawEdNum>=maxDrawNum then --已领取
            btnStr = getlocal("activity_hadReward")
            btnType = 3
        end
        
        local function listBtnCallback()
            PlayEffect(audioCfg.mouseClick)
            
            if(btnType == 1)then
                G_goToDialog(taskType, self.layerNum+1, true)
            elseif(btnType == 2)then
                local function getRewardCallback(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true and sData.data.hlddp then
                        acHlddpVoApi:updateData(sData.data.hlddp)

                        G_dadian2("ac_hlddp_task_"..idx,canDrawNum)

                        local rdTb=sData.data.hlddp.r
                        local function addFun(rrrrTb,objTb)
                            for k,v in pairs(objTb) do
                                local rr={hlddp={}}
                                rr.hlddp[k]=v
                                table.insert(rrrrTb,rr)
                            end
                            return rrrrTb
                        end
                        local rd={}
                        rd=addFun(rd,rdTb[1])
                        rd=addFun(rd,rdTb[2])
                        -- "reward":[{"aw":{"ap4":5}}]
                        FormatItem2(rd,false,true)
                        self:updateUI()
                    end
                end
                socketHelper:hlddp_reward(idx + 1, canDrawNum, getRewardCallback)
            end
        end
        local btnItem
        -- if(btnType == 1)then
            btnItem = GetButtonItem("ac_hlddp_btn_bn.png", "ac_hlddp_btn_bn.png", "ac_hlddp_btn_bn.png", listBtnCallback, nil, " ", G_t8)
        -- else
        --     btnItem = GetButtonItem("allianceshare_green.png", "allianceshare_green2.png", "allianceshare_green2.png", listBtnCallback, nil, " ", G_t8)
        -- end
        btnItem:setScaleX(140 / btnItem:getContentSize().width)
        btnItem:setScaleY(63 / btnItem:getContentSize().height)
        local btnMenu = CCMenu:createWithItem(btnItem);
        btnMenu:setPosition(ccp(510, 45))
        btnMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 5);
        backSprie:addChild(btnMenu)
        
        local btnLabel = GetTTFLabel(btnStr, 25)
        btnLabel:setAnchorPoint(ccp(0.5, 0.5))
        btnLabel:setPosition(510, 45)
        backSprie:addChild(btnLabel, 1)
        
        if(btnType == 1)then -- 前往
            btnItem:setEnabled(true)
        elseif(btnType == 2)then -- 可领取
            btnItem:setEnabled(true)
        elseif(btnType == 3)then -- 已领取
            btnItem:setEnabled(false)
        end

        local limitLb = GetTTFLabel(getlocal("ac_hyhx_lab15",{maxDrawNum-drawEdNum,maxDrawNum}),22)
        limitLb:setPosition(560, 100)
        limitLb:setAnchorPoint(ccp(1, 0.5))
        backSprie:addChild(limitLb)
        if vo.version == 2 then
            limitLb:setFontSize(18)
            limitLb:setPositionY(90)
        end
        return cell
    elseif fn == "ccTouchBegan" then
        self.isMoved = false
        return true
    elseif fn == "ccTouchMoved" then
        self.isMoved = true
    elseif fn == "ccTouchEnded" then
    end
end

function acHlddpTab1:updateUI()
    local acVo = acHlddpVoApi:getAcVo()
    
    self.tv:reloadData()
    self.tv2:reloadData()
end

function acHlddpTab1:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
end
