acSevendaysDialog=commonDialog:new()

function acSevendaysDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.bgLayer=nil
    self.layerNum=nil
    self.tv =nil

    self.dayBtns={}
    self.tabBtns={}
    self.dayTips={}
    self.dayTipLbs={}
    self.tabTips={}
    self.tabTipLbs={}
    self.tabLbs={}

    self.data={}
    self.dayIdx=1
    self.tabIdx=1
    
    self.listData = {}

    require "luascript/script/config/gameconfig/sevendaysCfg"

    return nc;
end

function acSevendaysDialog:initSevenDaysDialog()
    local acVo=acSevendaysVoApi:getAcVo()
    -- local yPosOffset = 0
    -- if G_isIphone5()==true then
    --     yPosOffset=1136-960
    -- end

    -- self.panelLineBg:setAnchorPoint(ccp(0.5,1))
    -- self.panelLineBg:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height-90))
    -- self.panelLineBg:setContentSize(CCSizeMake(600,850+yPosOffset))
    -- self.panelLineBg:setVisible(false)
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end

    local function tmpFuction( ... )
    end
    local upBg = LuaCCSprite:createWithSpriteFrameName("acSevendays_bkg2.jpg",tmpFuction)      
    upBg:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-81))
    self.bgLayer:addChild(upBg)
    upBg:setTouchPriority(-(self.layerNum-1)*20-6)
    upBg:setAnchorPoint(ccp(0.5,1))

    G_addOneEff(upBg, ccp(100, 110), 8, "acSevendays_7eff" ,{delay=0.12, scale=1, isblend=true})

    self.imgSp2=G_addSp(upBg, ccp(0,0), "acSevendays_sg.png", {anchorCcp=ccp(1,0), scale=1.8, childNum=20})
    local function moveFun()
      self.imgSp2:setPosition(0,0)
    end
    local mvTo=CCMoveTo:create(3,ccp(G_SW+G_getW(self.imgSp2),0))
    local callFunc=CCCallFunc:create(moveFun)
    local seq=CCSequence:createWithTwoActions(mvTo,callFunc)
    self.imgSp2:runAction(CCRepeatForever:create(seq))

    local timeStr=activityVoApi:getActivityTimeStr(acVo.st,acVo.acEt)
    local messageLabel=GetTTFLabel(getlocal("activity_timeLabel")..timeStr,20)
    messageLabel:setAnchorPoint(ccp(0,1))
    messageLabel:setPosition(ccp(168, G_VisibleSizeHeight-95))
    self.bgLayer:addChild(messageLabel)
    -- messageLabel:setColor(ccc3(243,209,92))
    
    local desTv,desLabel=G_LabelTableView(CCSizeMake(360,75),getlocal("activity_sevendays_desc"),20,kCCTextAlignmentLeft)
    self.bgLayer:addChild(desTv)
    desTv:setPosition(ccp(268,G_VisibleSizeHeight-220))
    -- desTv:setAnchorPoint(ccp(0.5,1))
    desTv:setTableViewTouchPriority(-(self.layerNum-1)*20-6)
    desTv:setMaxDisToBottomOrTop(100)
    -- desLabel:setColor(ccc3(254,246,206))

    local function dayClickHandler(object,name,tag)  
        PlayEffect(audioCfg.mouseClick)
        local idx=tag-1000
        local dayUnlock = ((G_getWeeTs(base.serverTime)-G_getWeeTs(acVo.st))/86400)+1
        if(idx>dayUnlock)then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_sevendays_unlock",{idx}),30)
            return
        end

        for i=1,#self.data do
            self.dayBtns[i]:setVisible(false)
        end
        self.dayBtns[idx]:setVisible(true)
        self.dayIdx=idx

        self:initListData()
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)

        self:refreshTabTips()
    end
    for i=1,#self.data do
        local posTb=ccp(10+(i-1)*90,G_SH-330)
        local dayBtn =CCSprite:createWithSpriteFrameName("acSevendays_day_btn1.png")      
        dayBtn:setPosition(posTb)
        self.bgLayer:addChild(dayBtn,2)
        dayBtn:setAnchorPoint(ccp(0,0.5))
        dayBtn:setVisible(false)
        self.dayBtns[i]=dayBtn

        local dayBtnDown =LuaCCSprite:createWithSpriteFrameName("acSevendays_day_btn2.png",dayClickHandler)        
        dayBtnDown:setTag(1000+i)
        dayBtnDown:setTouchPriority(-(self.layerNum-1)*20-5)
        dayBtnDown:setAnchorPoint(ccp(0,0.5))
        dayBtnDown:setPosition(posTb)
        self.bgLayer:addChild(dayBtnDown,1)

        local dayCountLb=GetTTFLabel(getlocal("activity_sevendays_dayCount",{i}),G_t5)
        dayCountLb:setAnchorPoint(ccp(0.5,0.5))
        dayCountLb:setPosition(ccp(dayBtn:getPositionX()+dayBtn:getContentSize().width/2,dayBtn:getPositionY()))
        self.bgLayer:addChild(dayCountLb,3)

        local newsIcon =CCSprite:createWithSpriteFrameName("NumBg.png")
        newsIcon:setAnchorPoint(CCPointMake(0.5,0.5))
        newsIcon:setPosition(ccp(posTb.x+G_getW(dayBtn)-10,posTb.y+dayBtn:getContentSize().height/2-10))
        -- newsIcon:setVisible(false)
        newsIcon:setScale(1)
        self.bgLayer:addChild(newsIcon,3)
        self.dayTips[i]=newsIcon

        local newsNumLabel = GetTTFLabel("0",G_t11)
        newsNumLabel:setPosition(ccp(newsIcon:getContentSize().width/2,newsIcon:getContentSize().height/2))
        newsIcon:addChild(newsNumLabel,1)
        self.dayTipLbs[i]=newsNumLabel
    end

    local function tabClickHandler(object,name,tag)  
        PlayEffect(audioCfg.mouseClick)
        local idx=tag-10000
        for i=1,#self.data[self.dayIdx] do
            self.tabBtns[i]:setVisible(false)
        end
        self.tabBtns[idx]:setVisible(true)
        self.tabIdx=idx
            
        self:initListData()
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
    for i=1,#self.data[self.dayIdx] do
        local posTb=ccp(10+210*(i-1),G_VisibleSizeHeight-380)
        local tabBtn =CCSprite:createWithSpriteFrameName("acSevendays_tab_btn1.png")      
        tabBtn:setPosition(posTb)
        self.bgLayer:addChild(tabBtn,2)
        tabBtn:setAnchorPoint(ccp(0,1))
        tabBtn:setVisible(false)
        self.tabBtns[i]=tabBtn

        local tabBtnDown =LuaCCSprite:createWithSpriteFrameName("acSevendays_tab_btn2.png",tabClickHandler)        
        tabBtnDown:setTag(10000+i)
        tabBtnDown:setTouchPriority(-(self.layerNum-1)*20-6)
        tabBtnDown:setAnchorPoint(ccp(0,1))
        tabBtnDown:setPosition(posTb)
        self.bgLayer:addChild(tabBtnDown,1)

        local fontSize = G_getLS(G_t5, 16)
        local tabCountLb=GetTTFLabelWrap(getlocal("activity_sevendays_tabCount"..self.dayIdx..i),fontSize,CCSizeMake(120,50),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        tabCountLb:setAnchorPoint(ccp(0.5,0.5))
        tabCountLb:setPosition(ccp(tabBtn:getPositionX()+G_getW(tabBtnDown)*0.5,tabBtn:getPositionY()-tabBtn:getContentSize().height/2))
        self.bgLayer:addChild(tabCountLb,3)
        self.tabLbs[i]=tabCountLb

        local newsIcon =CCSprite:createWithSpriteFrameName("NumBg.png")
        newsIcon:setAnchorPoint(CCPointMake(0.5,0.5))
        newsIcon:setPosition(ccp(posTb.x+tabBtn:getContentSize().width-10,posTb.y-10))
        newsIcon:setScale(1)
        self.bgLayer:addChild(newsIcon,3)
        self.tabTips[i]=newsIcon

        local newsNumLabel = GetTTFLabel("0",G_t11)
        newsNumLabel:setPosition(ccp(newsIcon:getContentSize().width/2,newsIcon:getContentSize().height/2))
        newsIcon:addChild(newsNumLabel,1)
        self.tabTipLbs[i]=newsNumLabel
    end
    dayClickHandler(nil,nil,1001) 
    tabClickHandler(nil,nil,10001)  

    self:refreshTips()
end

function acSevendaysDialog:initTableView()
    local function realOepnCallback(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.sevendays then
            --print_r(sData.data.sevendays,"sevendays_refresh")
            acSevendaysVoApi:updata(sData.data.sevendays)

            local acVo=acSevendaysVoApi:getAcVo()
            self.data = sevendaysCfg[acVo.cfg].taskList
            self:initListData()
            local function callBack(...)
                return self:eventHandler(...)
            end
            local hd= LuaEventHandler:createHandler(callBack)
            self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW,G_VisibleSizeHeight-480),nil)
            self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
            self.tv:setAnchorPoint(ccp(0,0))
            self.tv:setPosition(ccp(0,40))
            self.tv:setMaxDisToBottomOrTop(120)
            self.bgLayer:addChild(self.tv,5)

            self:initSevenDaysDialog()
        end
    end
    socketHelper:sevendays_refresh(realOepnCallback)
end

-- 可领取的项目放在上面
function acSevendaysDialog:initListData()
    self.listData = {}
    local acVo=acSevendaysVoApi:getAcVo()
    for k,v in pairs(self.data[self.dayIdx][self.tabIdx]) do
        local curNum = 0
        if(acVo.cur[v.type])then
            curNum = acVo.cur[v.type]
        end
        if(curNum>=v.price[#v.price] and acVo.task["day"..self.dayIdx][v.index]==0 and v.type~="sd24")then
            table.insert(self.listData,v)
        elseif(curNum<=v.price[#v.price] and acVo.task["day"..self.dayIdx][v.index]==0 and v.type=="sd24")then
            table.insert(self.listData,v)
        end
    end

    for k,v in pairs(self.data[self.dayIdx][self.tabIdx]) do
        local curNum = 0
        if(acVo.cur[v.type])then
            curNum = acVo.cur[v.type]
        end
        if((curNum<v.price[#v.price] or acVo.task["day"..self.dayIdx][v.index]==1) and v.type~="sd24")then
            table.insert(self.listData,v)
        elseif((curNum>v.price[#v.price] or acVo.task["day"..self.dayIdx][v.index]==1) and v.type=="sd24")then
            table.insert(self.listData,v)
        end
    end
end

function acSevendaysDialog:eventHandler(handler,fn,idx,cel)
    local acVo=acSevendaysVoApi:getAcVo()
    if fn=="numberOfCellsInTableView" then
        return #self.data[self.dayIdx][self.tabIdx]
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(620,150)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("acSevendays_bkg.png",CCRect(12,12,1,1),function () end)
        backSprie:setContentSize(CCSizeMake(620,150-4))
        backSprie:setPosition(ccp(10,150/2))
        backSprie:setAnchorPoint(ccp(0,0.5))
        backSprie:setTouchPriority(-(self.layerNum-1)*20-1)    
        cell:addChild(backSprie,1)

        G_addSp(backSprie, ccp(0,150), "acSevendays_titleBkg.png", {anchorCcp=ccp(0,1), childNum=1})

        local data = self.listData[idx+1]

        local curNum = 0
        if(acVo.cur[data.type])then
            curNum = acVo.cur[data.type]
        end
        local descStr = getlocal("activity_sevendays_"..data.type,{data.price[1],data.price[2],curNum})-- .. getlocal("activity_sevendays_cur",{curNum})
        if(data.type=="sd24" and curNum==0)then
            descStr = getlocal("activity_sevendays_"..data.type,{data.price[1],data.price[2],"---"})
        end
        local descLb = GetTTFLabelWrap(descStr,G_getLS(20,18),CCSizeMake(400,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        descLb:setPosition(10,150-5)
        descLb:setAnchorPoint(ccp(0,1))
        backSprie:addChild(descLb,5)
        -- descLb:setColor(ccc3(254,246,206))

        local award=FormatItem(data.reward)
        for j=1,#award do
            local icon,iconScale=G_getItemIcon(award[j],70,true,self.layerNum)
            icon:setTouchPriority(-(self.layerNum-1)*20-2)
            icon:setAnchorPoint(ccp(0,0.5))
            icon:setPosition(ccp(20+(j-1)*90,50))
            backSprie:addChild(icon)

            local numLabel=GetTTFLabel("x"..award[j].num,18/iconScale)
            numLabel:setAnchorPoint(ccp(1,0))
            numLabel:setPosition(icon:getContentSize().width-10,-5)
            icon:addChild(numLabel,1)
        end

        local btnStr = getlocal("ac_anniversary2_btn_get")
        if(acVo.task["day"..self.dayIdx][data.index]==1)then
            btnStr = getlocal("ac_anniversary2_btn_got")
        end

        local function listBtnCallback()
            PlayEffect(audioCfg.mouseClick)
            local function getRewardCallback(fn,data)
                local ret,sData=base:checkServerData(data)
                print_r(sData,"getRewardCallback")
                if ret==true then
                    acVo:updateSpecialData(sData.data.sevendays)
                    local award={}
                    for k,v in pairs(sData.data.reward) do
                        local obj=FormatItem(v)[1]
                        table.insert(award,obj)
                        G_addPlayerAward(obj.type, obj.key, obj.id,tonumber(obj.num),nil,true)
                    end
                    G_showRewardTip(award,true)
                    self:refreshUI()
                end
            end
            socketHelper:sevendays_taskreward(self.dayIdx,data.index,getRewardCallback)
        end
        local btnItem = GetButtonItem("ac_common_btn15.png","ac_common_btn16.png","ac_common_btn16.png",listBtnCallback,nil,btnStr,G_t8)
        local btnMenu=CCMenu:createWithItem(btnItem);
        btnMenu:setPosition(ccp(530,65))
        btnMenu:setTouchPriority(-(self.layerNum-1)*20-5);
        backSprie:addChild(btnMenu)

        -- print(curNum,data.price[#data.price],acVo.task["day"..self.dayIdx][data.index])
        if(curNum>=data.price[#data.price] and acVo.task["day"..self.dayIdx][data.index]==0 and data.type~="sd24")then --条件满足
            btnItem:setEnabled(true)
        elseif(curNum<=data.price[#data.price] and acVo.task["day"..self.dayIdx][data.index]==0 and data.type=="sd24" and curNum~=0)then --条件满足
            btnItem:setEnabled(true)
        else
            btnItem:setEnabled(false)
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

function acSevendaysDialog:updateUI()
end

function acSevendaysDialog:refreshUI()
    self:initListData()
    local recordPoint=self.tv:getRecordPoint()
    self.tv:reloadData()
    self.tv:recoverToRecordPoint(recordPoint)

    self:refreshTips()
end

function acSevendaysDialog:refreshTips()
    local acVo=acSevendaysVoApi:getAcVo()
    local dayUnlock = ((G_getWeeTs(base.serverTime)-G_getWeeTs(acVo.st))/86400)+1
    for k,v in pairs(self.data) do
        local dayTipCount = 0
        for kk,vv in pairs(v) do
            for kkk,vvv in pairs(vv) do
                local curNum = 0
                if(acVo.cur[vvv.type])then
                    curNum = acVo.cur[vvv.type]
                end
                if(curNum>=vvv.price[#vvv.price] and acVo.task["day"..k][vvv.index]==0 and vvv.type~="sd24")then
                    dayTipCount = dayTipCount + 1
                elseif(curNum<=vvv.price[#vvv.price] and acVo.task["day"..k][vvv.index]==0 and vvv.type=="sd24" and curNum~=0)then
                    dayTipCount = dayTipCount + 1
                end
            end
        end

        if(dayTipCount>0 and k<=dayUnlock)then
            self.dayTips[k]:setVisible(true)
        else
            self.dayTips[k]:setVisible(false)
        end
        self.dayTipLbs[k]:setString(dayTipCount)
    end

    self:refreshTabTips()
end

function acSevendaysDialog:refreshTabTips()
    local acVo=acSevendaysVoApi:getAcVo()
    for k,v in pairs(self.data) do
        if(self.dayIdx==k)then
            for kk,vv in pairs(v) do
                local tabTipCount = 0
                for kkk,vvv in pairs(vv) do
                    local curNum = 0
                    if(acVo.cur[vvv.type])then
                        curNum = acVo.cur[vvv.type]
                    end
                    if(curNum>=vvv.price[#vvv.price] and acVo.task["day"..k][vvv.index]==0 and vvv.type~="sd24")then
                        tabTipCount = tabTipCount + 1
                    elseif(curNum<=vvv.price[#vvv.price] and acVo.task["day"..k][vvv.index]==0 and vvv.type=="sd24" and curNum~=0)then
                        tabTipCount = tabTipCount + 1
                    end
                end

                if(tabTipCount>0)then
                    self.tabTips[kk]:setVisible(true)
                else
                    self.tabTips[kk]:setVisible(false)
                end
                self.tabTipLbs[kk]:setString(tabTipCount)
            end
        end
    end

    for i=1,#self.data[self.dayIdx] do
        self.tabLbs[i]:setString(getlocal("activity_sevendays_tabCount"..self.dayIdx..i))
    end
end

function acSevendaysDialog:fastTick( )
    
end

function acSevendaysDialog:tick()
    if acSevendaysVoApi:isEnd()==true then
        self:close()
        do return end
    end
end
function acSevendaysDialog:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
