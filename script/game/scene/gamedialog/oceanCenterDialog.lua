oceanCenterDialog=commonDialog:new()

function oceanCenterDialog:new(layerNum)
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("worldWar/worldWarCommon.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/serverWarLocal/serverWarLocalIcon.plist")
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.leftBtn=nil
    self.expandIdx={}
    self.layerNum=layerNum
    self.tipSp=nil
    return nc
end

--设置或修改每个Tab页签
function oceanCenterDialog:resetTab()

    local index=0
    local tabHeight=0
    for k,v in pairs(self.allTabs) do
         local  tabBtnItem=v

         if index==0 then
         tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+20,self.bgSize.height-tabBtnItem:getContentSize().height/2-80-tabHeight)
         elseif index==1 then
         tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+23+tabBtnItem:getContentSize().width,self.bgSize.height-tabBtnItem:getContentSize().height/2-80-tabHeight)
         elseif index==2 then
         tabBtnItem:setPosition(521,self.bgSize.height-tabBtnItem:getContentSize().height/2-80-tabHeight)

         end
         if index==self.selectedTabIndex then
             tabBtnItem:setEnabled(false)
         end
         index=index+1
    end

    self.panelLineBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-20, G_VisibleSizeHeight - 100))
    self.panelLineBg:setPosition(ccp(G_VisibleSizeWidth/2, self.bgLayer:getContentSize().height/2-36))
        

end

function oceanCenterDialog:initFunctionTb()

    local fontSize = 25

    local function callBack1()
        serverWarPersonalVoApi:showMainDialog(self.layerNum+1)
    end

    local function callBack11()
        local td=smallDialog:new()
        local str1 = getlocal("serverwar_info1")
        local str2 = getlocal("serverwar_info2")
        local str3 = getlocal("serverwar_info3")
        local str4 = getlocal("serverwar_info4")
        local tabStr = {" ",str4,str3,str2,str1," "}
        local colorTb = {nil,G_ColorRed,G_ColorWhite,G_ColorWhite,G_ColorWhite,nil}
        local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,fontSize,colorTb)
        sceneGame:addChild(dialog,self.layerNum+1)
    end

    self.functionTb={}

    -- 个人跨服战
    local serverWarTb={icon="serverWarPIcon.png",nameKey="serverwar_title",callBack=callBack1,callBack2=callBack11,type=2, index = 1}
    table.insert(self.functionTb,serverWarTb)

    -- 军团跨服战
    local function callBack3()
        serverWarTeamVoApi:showMainDialog(self.layerNum+1)
    end

    local function callBack31()
        local td=smallDialog:new()
        local str1 = getlocal("serverwarteam_info1")
        local str2 = getlocal("serverwarteam_info2")
        local str3 = getlocal("serverwarteam_info3")
        local str4 = getlocal("serverwarteam_info4")
        local str5 = getlocal("serverwarteam_info5")
        local tabStr = {" ",str5,str4,str3,str2,str1," "}
        local colorTb = {nil,G_ColorRed,G_ColorWhite,G_ColorWhite,G_ColorWhite,G_ColorWhite,nil}
        local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,fontSize,colorTb)
        sceneGame:addChild(dialog,self.layerNum+1)
    end

    -- 军团跨服战
    local serverWarTb={icon="serverWarTIcon.png",nameKey="serverwarteam_title",callBack=callBack3,callBack2=callBack31,type=3,index=2}
    table.insert(self.functionTb,serverWarTb)

    -- 
    -- if base.serverWarTeamSwitch==1 then
    --     local function getWarInfoHandler()
    --         if(serverWarTeamVoApi:checkShowServerWar())then
                
    --             if self.tv then
    --                 self.tv:reloadData()
    --             end
    --         end
    --     end
    --     if serverWarTeamVoApi:checkShowServerWar() then
    --     else
    --         serverWarTeamVoApi:getWarInfo(getWarInfoHandler)
    --     end
    -- end

    -- 世界争霸赛
    local function callBack4()
        worldWarVoApi:showMainDialog(self.layerNum+1)
    end
    local function callBack41()
        local td=smallDialog:new()
        local str1 = getlocal("world_war_outtip1")
        local str2 = getlocal("world_war_outtip2")
        local str3 = getlocal("world_war_outtip3")
        local tabStr = {" ",str3,str2,str1," "}
        local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25)
        sceneGame:addChild(dialog,self.layerNum+1)
    end
    local worldWarTb={icon="ww_icon.png",nameKey="world_war_title",callBack=callBack4,callBack2=callBack41,index=3}
    table.insert(self.functionTb,worldWarTb)

    
    local function callBack91()
        local td=smallDialog:new()
        local str1 = getlocal("serverWarLocal_info1")
        local str2 = getlocal("serverWarLocal_info2")
        local str3 = getlocal("serverWarLocal_info3")
        local tabStr = {" ",str3,str2,str1," "}
        local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25)
        sceneGame:addChild(dialog,self.layerNum+1)
    end
    local function callBack9()
        if playerVoApi:getPlayerLevel()<serverWarLocalCfg.limitLevel then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("local_war_level_limit",{serverWarLocalCfg.limitLevel}),30)
            do return end
        end
        if(SocketHandler2==nil)then
            smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("socket2notSupport"),true,self.layerNum+1)
            do return end
        end
        local selfAlliance=allianceVoApi:getSelfAlliance()
        if selfAlliance and selfAlliance.aid then
            local function getInitDataCallback()
                local function getApplyDataCallback()
                    require "luascript/script/game/gamemodel/serverWarLocal/serverWarLocalVoApi"
                    serverWarLocalVoApi:showMainDialog(self.layerNum+1)
                    if serverWarLocalVoApi:checkStatus()>=30 and serverWarLocalVoApi:getFunds()>0 then
                        serverWarLocalVoApi:extractFunds(self.layerNum+2)
                    end
                end
                serverWarLocalVoApi:getApplyData(getApplyDataCallback)
            end
            serverWarLocalVoApi:getInitData(getInitDataCallback)
        else
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("serverWarLocal_no_alliance_tip"),30)
        end
    end
    local serverWarLocalTb={icon="serverWarLocalIcon.png",nameKey="serverWarLocal_title",callBack=callBack9,callBack2=callBack91,index=4}
    table.insert(self.functionTb,serverWarLocalTb)

    -- 按钮排序
    local function sortAsc(a, b)
        if a and b and a.index and b.index and tonumber(a.index) and tonumber(b.index) then
            return a.index < b.index
        end
    end
    table.sort(self.functionTb,sortAsc)
    self:refreshBtnState()
end

--设置对话框里的tableView
function oceanCenterDialog:initTableView()
    self:initFunctionTb()
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    local height=0;
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-10,self.bgLayer:getContentSize().height-25-120),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(20,30))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(120)
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function oceanCenterDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return SizeOfTable(self.functionTb)
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
        tmpSize=CCSizeMake(400,160) 
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local rect = CCRect(0, 0, 50, 50);
        local capInSet = CCRect(20, 20, 10, 10);
        local function cellClick(hd,fn,idx)
        end
        local hei =150
        local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("newUI_task_item_bg.png",capInSet,cellClick)
        backSprie:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-40, hei))
        backSprie:ignoreAnchorPointForPosition(false);
        backSprie:setAnchorPoint(ccp(0,0));
        backSprie:setTag(1000+idx)
        backSprie:setIsSallow(false)
        backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
        cell:addChild(backSprie,1)

        local mIcon=CCSprite:createWithSpriteFrameName(self.functionTb[idx+1].icon)
        mIcon:setAnchorPoint(ccp(0,0.5))
        mIcon:setPosition(ccp(10,backSprie:getContentSize().height/2))
        backSprie:addChild(mIcon)

        local nameFontSize = 28
        if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
            nameFontSize = 25
        end
        local qualityLb=GetTTFLabelWrap(getlocal(self.functionTb[idx+1].nameKey),nameFontSize,CCSizeMake(200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        qualityLb:setAnchorPoint(ccp(0,0.5))
        qualityLb:setPosition(ccp(mIcon:getPositionX()+mIcon:getContentSize().width+15,backSprie:getContentSize().height/2))
        backSprie:addChild(qualityLb)

        local function callBack()
            -- 0604添加tv拖动判断
            if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                self.functionTb[idx+1].callBack2()
            end
        end

        local menuItem = GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",callBack,11,nil,nil)
        local menu = CCMenu:createWithItem(menuItem);
        menu:setPosition(ccp(360,backSprie:getContentSize().height/2));
        menu:setTouchPriority(-(self.layerNum-1)*20-2);
        backSprie:addChild(menu,3);

        -- 按钮是否可点击
        local btnEnabled = false  
        -- 按钮文字
        local btnFont = getlocal("not_open")
        if self.functionTb[idx+1].btnFlag==true then
            btnEnabled = true
            btnFont = getlocal("allianceWar_enter")
        end

        local function onSelectAll()
            -- 0604添加tv拖动判断
            if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                self.functionTb[idx+1].callBack()
            end
        end
        local selectAllItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",onSelectAll,nil,btnFont,25)
        selectAllItem:setAnchorPoint(ccp(1,0.5))
        selectAllItem:setEnabled(btnEnabled)
        local selectAllBtn=CCMenu:createWithItem(selectAllItem)
        selectAllBtn:setTouchPriority(-(self.layerNum-1)*20-2)
        selectAllBtn:setPosition(ccp(backSprie:getContentSize().width-10,backSprie:getContentSize().height/2))
        backSprie:addChild(selectAllBtn)
       
        -- if self.functionTb[idx+1].type==3 and btnEnabled==true then
        --     self.tipSp = CCSprite:createWithSpriteFrameName("IconTip.png")
        --     self.tipSp:setPosition(ccp(selectAllItem:getContentSize().width-10,selectAllItem:getContentSize().height-10))
        --     self.tipSp:setTag(11)
        --     self.tipSp:setVisible(false)
        --     selectAllItem:addChild(self.tipSp)
        --     if serverWarTeamVoApi:isTotalShowTip()==true then
        --         self.tipSp:setVisible(true)
        --     end
        -- end

        return cell
   elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
   elseif fn=="ccTouchMoved" then
        self.isMoved=true
   elseif fn=="ccTouchEnded"  then
       
   end
end

--点击tab页签 idx:索引
function oceanCenterDialog:tabClick(idx)
        PlayEffect(audioCfg.mouseClick)
        
        for k,v in pairs(self.allTabs) do
         if v:getTag()==idx then
            v:setEnabled(false)
            self.selectedTabIndex=idx
            self:tabClickColor(idx)
            self:doUserHandler()
            -- self:getDataByType(idx)
            
         else
            v:setEnabled(true)
         end
    end

    -- self:resetForbidLayer()
end

--用户处理特殊需求,没有可以不写此方法
function oceanCenterDialog:doUserHandler()

end

--点击了cell或cell上某个按钮
function oceanCenterDialog:cellClick(idx)

end

function oceanCenterDialog:tick()
    -- if self.tipSp then
    --     if serverWarTeamVoApi:isTotalShowTip()==true then
    --         self.tipSp:setVisible(true)
    --     else
    --         self.tipSp:setVisible(false)
    --     end
    -- end
end

-- 刷新按钮状态
function oceanCenterDialog:refreshBtnState()

    if self.functionTb==nil then
        do return end
    end
    -- 是否开启了跨服战，如有开启，则拉一下服务器列表
    local getServerListFlag = false
    -- 判断按钮状态
    for k,v in pairs(self.functionTb) do
        if v.index==1 then -- 个人跨服战
            self.functionTb[k].btnFlag = serverWarPersonalVoApi:checkShowServerWar()
            if getServerListFlag==false then
                getServerListFlag = self.functionTb[k].btnFlag
            end
        elseif v.index==2 then
            self.functionTb[k].btnFlag = serverWarTeamVoApi:checkShowServerWar()
            if getServerListFlag==false then
                getServerListFlag = self.functionTb[k].btnFlag
            end
        elseif v.index==3 then -- 世界争霸赛
            self.functionTb[k].btnFlag = worldWarVoApi:checkShowWorldWar()
            if getServerListFlag==false then
                getServerListFlag = self.functionTb[k].btnFlag
            end
        elseif v.index==4 then -- 世界争霸赛
            self.functionTb[k].btnFlag = serverWarLocalVoApi:checkStatus()>0
            if getServerListFlag==false then
                getServerListFlag = self.functionTb[k].btnFlag
            end
        end
    end
    -- 请求服务器列表
    if(getServerListFlag)then
        G_getServerCfgFromHttp(true)
    end
    -- 刷新tableview
    if self.tv then
        if self.tv then
            self.tv:reloadData()
        end
    end

end

function oceanCenterDialog:dispose()
    self.tipSp=nil
    self.expandIdx=nil
    
    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("worldWar/worldWarCommon.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("worldWar/worldWarCommon.pvr.ccz")

    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/serverWarLocal/serverWarLocalIcon.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/serverWarLocal/serverWarLocalIcon.pvr.ccz")

    self=nil

end




