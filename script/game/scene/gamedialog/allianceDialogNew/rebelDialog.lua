rebelDialog=commonDialog:new()

function rebelDialog:new(layerNum)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.layerNum=layerNum
    self.leftTimeTb={}
    self.noListLbTb={}
    self.descLb = nil -- 最下方的提示信息
    self.listBg = nil
    self.headBg = nil

    G_ap("public/seaDrillWar/seaDrillWar")
    G_ap("public/acYdcz/acYdczImage")
    return nc
end

function rebelDialog:getTabBtnPic(tabNum,tabIdx,worldCup)
    return "tabBtnSmall.png","tabBtnSmall_Selected.png"
end

--设置或修改每个Tab页签
function rebelDialog:resetTab()
    local index=0
    self.tabNum = SizeOfTable(self.allTabs)
    local space = (G_SW-10)/self.tabNum
    local pxTb = G_getIconSequencePosx(2,space,G_SW/2,self.tabNum)
    for k,v in pairs(self.allTabs) do
        local  tabBtnItem=v
        tabBtnItem:setPosition(pxTb[k],G_SH-267)
        local scaleTmp = (space-2)/G_getW(tabBtnItem)
        tabBtnItem:setScale(scaleTmp)

        if index==self.selectedTabIndex then
            tabBtnItem:setEnabled(false)
        end
        index=index+1
    end
end

--点击tab页签 idx:索引
function rebelDialog:tabClick(idx)
    PlayEffect(audioCfg.mouseClick)
    for k,v in pairs(self.allTabs) do
        if v:getTag()==idx then
            v:setEnabled(false)
            self.selectedTabIndex=idx
            self:tabClickColor(idx)
            if self.tv then
                if idx == 0 then
                    self.tv:setViewSize(CCSizeMake(self.listBg:getContentSize().width-20,self.listBg:getContentSize().height-20))
                else
                    self.tv:setViewSize(CCSizeMake(self.listBg:getContentSize().width-20,self.listBg:getContentSize().height-65))
                end
                self.tv:reloadData()
            end
            self:doUserHandler()
        else
            v:setEnabled(true)
        end
    end  
end

--设置对话框里的tableView
function rebelDialog:initTableView()

    self.panelLineBg:setVisible(false)
    
    local descBg = G_addSp(self.bgLayer, ccp(G_SW/2,G_SH-81), "ac_ydcz_topBg.jpg", {anchorCcp=ccp(0.5,1), childNum=1, layerNum=self.layerNum, touchNum=6, callFun=function()end})

    local iconName="rebelPic.png"
    if G_getBHVersion()==2 then
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/banhao_change.plist")
        iconName = "rebelPic_banhao.png"
    end

    local icon=G_addSp(descBg, ccp(70,G_getH(descBg)/2), iconName, {anchorCcp=ccp(0.5,0.5), childNum=1})

    local killcount=rebelVoApi:getKillcount()
    local rewardLimit=rebelCfg.rewardLimit
    local descStr=getlocal("alliance_rebel_info_desc",{rewardLimit,killcount})

    local desTv, desLabel = G_LabelTableView(CCSizeMake(400,descBg:getContentSize().height - 20),descStr,G_getLS(20,16),kCCTextAlignmentLeft)
    desTv:setPosition(ccp(145,10))
    desTv:setTableViewTouchPriority(-(self.layerNum-1)*20-7)
    desTv:setMaxDisToBottomOrTop(50)
    descBg:addChild(desTv,1)

    local function tipTouch()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local contentTb={
            getlocal("alliance_rebel_help_title1"),
            getlocal("alliance_rebel_help_content1"),
            getlocal("alliance_rebel_help_title2"),
            getlocal("alliance_rebel_help_content2_1"),
            getlocal("alliance_rebel_help_content2_2",{math.floor(rebelCfg.refreshTime/3600)}),
            getlocal("alliance_rebel_help_content2_3"),
            getlocal("alliance_rebel_help_content2_4"),
            getlocal("alliance_rebel_help_content2_5",{rebelCfg.damageRatio*100}),
            getlocal("alliance_rebel_help_content2_6",{rebelCfg.startDamage*100}),
            getlocal("alliance_rebel_help_content2_7",{math.floor(rebelCfg.recoverTime/60)}),
            getlocal("alliance_rebel_help_title3"),
            getlocal("alliance_rebel_help_content3",{rebelCfg.rewardLimit}),
        }
        if acYdczVoApi and acYdczVoApi:isEnd() == false then
            table.insert(contentTb, getlocal("alliance_rebel_help_title4"))
            table.insert(contentTb, getlocal("alliance_rebel_help_content4_1"))
            table.insert(contentTb, getlocal("alliance_rebel_help_content4_2"))
            table.insert(contentTb, getlocal("alliance_rebel_help_content4_3"))
        end
        local colorTb = {G_ColorGreen,nil,G_ColorGreen,nil,nil,nil,nil,nil,nil,nil,G_ColorGreen,nil}
        tipShowSmallDialog:showStrInfo(self.layerNum+1,true,true,nil,getlocal("help"),contentTb,colorTb,23)
    end
    local tipItem = GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",tipTouch,11,nil,nil)
    local spScale=1
    tipItem:setScale(spScale)
    local tipBtn = CCMenu:createWithItem(tipItem)
    tipBtn:setPosition(ccp(descBg:getContentSize().width-tipItem:getContentSize().width/2*spScale-20,descBg:getContentSize().height/2))
    tipBtn:setTouchPriority(-(self.layerNum-1)*20-7)
    descBg:addChild(tipBtn,1)

    self.listBg=G_addScale9Sp(self.bgLayer, ccp(G_SW/2,110), "newUI_bkg6.png", CCRect(14, 14, 2, 2), CCSizeMake(G_SW, G_SH-81-G_getH(descBg)-65-110), {anchorCcp=ccp(0.5,0), childNum=1, opacity=0})
    
    for index=1,3 do
        local noListStr=getlocal("alliance_rebel_no_list_desc"..index)
        local noListLb = self.noListLbTb[index]
        if self.listBg and noListLb == nil then
            noListLb=GetTTFLabelWrap(noListStr,G_t4,CCSizeMake(self.listBg:getContentSize().width-80,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            noListLb:setPosition(getCenterPoint(self.listBg))
            self.listBg:addChild(noListLb)
            self.noListLbTb[index] = noListLb
        end
        if index ~= self.selectedTabIndex + 1 then
            noListLb:setVisible(false)
        else
            local list=rebelVoApi:getRebelList(index)
            if list and SizeOfTable(list)>0 then
                noListLb:setVisible(false)
            else
                noListLb:setVisible(true)
            end
        end
    end

    local function callBack(...)
       return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.listBg:getContentSize().width-20,self.listBg:getContentSize().height-20),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20 - 4)
    self.tv:setPosition(ccp(10,10))
    self.listBg:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(80) 
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function rebelDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        local cellNum=0
        local list=rebelVoApi:getRebelList(self.selectedTabIndex + 1)
        if list and SizeOfTable(list)>0 then
            cellNum=SizeOfTable(list)
        end
        return cellNum
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(self.listBg:getContentSize().width-20,120)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local cellWidth=self.listBg:getContentSize().width-20
        local cellHeight=120

        local list=rebelVoApi:getRebelList(self.selectedTabIndex + 1)
        local rebelVo=list[idx+1]

        local backBg = G_addScale9Sp(cell, ccp(cellWidth/2,cellHeight/2), "newUI_bkg1.png", CCRect(13, 13, 2, 2), CCSizeMake(cellWidth, cellHeight-6), {anchorCcp=ccp(0.5,0.5), childNum=1})

        local bgWidth, bgHeight = G_getW(backBg), G_getH(backBg)

        if self.selectedTabIndex==0 then
            local id=rebelVo.id
            local totalLife=rebelVo.maxLife
            local leftLife=rebelVo.curLife
            local rebelLv=rebelVo.level
            local rebelID=rebelVo.num
            local place=rebelVo.place
            local fleeTime=rebelVo.fleeTime
            local leftTime=fleeTime-base.serverTime
            
            local tankId=rebelVoApi:getRebelIconTank(rebelLv,rebelID)
            local tid=(tonumber(tankId) or tonumber(RemoveFirstChar(tankId)))
            local tankSp=G_getTankPic(tid)
            if tankSp then
                tankSp:setScale(0.4)
                tankSp:setPosition(ccp(70,bgHeight/2))
                backBg:addChild(tankSp,1)
            end

            local barPx=275
            local scalex=0.95
            local per=(leftLife/totalLife)*100
            local perStr=""
            if per>0 and per<1 then
                perStr="1%"
            else
                perStr=G_keepNumber(per,0).."%"
            end
            AddProgramTimer(backBg,ccp(barPx,bgHeight/2-20),11,12,perStr,"newUI_proBkg3.png","newUI_pro333.png",13,1,1.5,nil,20)
            local timerSpriteLv=backBg:getChildByTag(11)
            timerSpriteLv=tolua.cast(timerSpriteLv,"CCProgressTimer")
            timerSpriteLv:setPercentage(per)
            
            local nameStr=rebelVoApi:getRebelName(rebelLv,rebelID,true)
            local nameLb=GetTTFLabelWrap(nameStr,G_getLS(22,18),CCSizeMake(180,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            nameLb:setAnchorPoint(ccp(0,0.5))
            nameLb:setPosition(ccp(barPx-timerSpriteLv:getContentSize().width/2*1.05*scalex,bgHeight/2+20))
            nameLb:setColor(G_ColorBlue)
            backBg:addChild(nameLb,1)
            local placeLb=GetTTFLabel(getlocal("city_info_coordinate_style",{place[1],place[2]}),20)
            placeLb:setAnchorPoint(ccp(1,0.5))
            placeLb:setPosition(ccp(barPx+timerSpriteLv:getContentSize().width/2*1.05*scalex,bgHeight/2+20))
            backBg:addChild(placeLb,1)

            local fleeStr=getlocal("serverwarteam_battleing")
            local fleeLb=GetTTFLabelWrap(fleeStr,G_getLS(22,18),CCSizeMake(100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            fleeLb:setAnchorPoint(ccp(0.5,0.5))
            fleeLb:setPosition(ccp(485,bgHeight/2+20))
            backBg:addChild(fleeLb,1)
            local leftTimeLb=GetTTFLabel(GetTimeStr(leftTime),20)
            leftTimeLb:setAnchorPoint(ccp(0.5,0.5))
            leftTimeLb:setPosition(ccp(485,bgHeight/2-20))
            backBg:addChild(leftTimeLb,1)
            if leftTime<60 then
                leftTimeLb:setColor(G_ColorRed)
            else
                leftTimeLb:setColor(G_ownedColor)
            end
            self.leftTimeTb[idx+1]={lb=leftTimeLb,id=id,leftTime=leftTime}

            local capInSet = CCRect(20, 20, 10, 10)
            local function gotoMap(hd,fn,idx)
                if self.tv and self.tv.getScrollEnable and self.tv.getIsScrolled then
                    if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                        if place and place[1] and place[2] then
                            for k,v in pairs(base.commonDialogOpened_WeakTb) do
                                local dialog = base.commonDialogOpened_WeakTb[k]
                                if dialog~=nil and dialog~=self and dialog.close then
                                    dialog:close()
                                end
                            end
                            local flag = mainUI:changeToWorld()
                            if flag == true then
                                self:close()
                                worldScene:focus(place[1],place[2])
                            end
                        end
                    end
                end
            end

            local attItem=GetButtonItem6("ac_ydcz_focus.png",gotoMap)
            local attBtn=CCMenu:createWithItem(attItem)
            attBtn:setPosition(ccp(bgWidth-45,bgHeight/2))
            attBtn:setTouchPriority(-(self.layerNum-1)*20-3)
            backBg:addChild(attBtn)
        elseif self.selectedTabIndex==3 then
            local rebel=rebelVo
            if rebel.x==nil or rebel.y==nil then
                do return cell end
            end
            local rebelLv,troopId=rebel.rebelLv,rebel.troopId
            local tankId=rebelVoApi:getRebelIconTank(rebelLv,troopId)
            local tid=(tonumber(tankId) or tonumber(RemoveFirstChar(tankId)))
            local nameStr=rebelVoApi:getRebelName(rebelLv,troopId,true)
            local tankSp=G_getTankPic(tid,nil,nil,nil,nil,false)
            if tankSp then
                tankSp:setScale(0.4)
                tankSp:setPosition(ccp(70,bgHeight/2))
                backBg:addChild(tankSp,1)
            end
            local leftPosX=150
            if nameStr then
                local nameLb=GetTTFLabelWrap(nameStr,G_getLS(22,18),CCSizeMake(250,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
                nameLb:setAnchorPoint(ccp(0,0.5))
                nameLb:setPosition(ccp(leftPosX,bgHeight/2+20))
                nameLb:setColor(G_ColorBlue)
                backBg:addChild(nameLb,1)

                local placeLb=GetTTFLabel(getlocal("search_base_report_desc_4",{rebel.x,rebel.y}),20)
                placeLb:setAnchorPoint(ccp(0,0.5))
                placeLb:setPosition(ccp(leftPosX,bgHeight/2-20))
                backBg:addChild(placeLb,1)
            end

            local rscolor=G_ColorWhite
            local rs=rebel.rs+1
            if rs==0 then
                rscolor=G_newYellowColor
            elseif rs==1 then
                rscolor=G_ColorEquipGreen
            elseif rs==2 then
                rscolor=G_ColorRedFlower
            end
            local stateLb=GetTTFLabelWrap(getlocal("rebel_state"..(rebel.rs+1)),G_getLS(22,18),CCSizeMake(80,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            stateLb:setAnchorPoint(ccp(0.5,0.5))
            stateLb:setPosition(ccp(475,bgHeight/2))
            stateLb:setColor(rscolor)
            backBg:addChild(stateLb,1)

            local function gotoMap(hd,fn,idx)
                if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                    for k,v in pairs(base.commonDialogOpened_WeakTb) do
                        local dialog = base.commonDialogOpened_WeakTb[k]
                        if dialog~=nil and dialog~=self and dialog.close then
                            dialog:close()
                        end
                    end
                    self:close()
                    mainUI:changeToWorld()
                    worldScene:focus(rebel.x,rebel.y)
                end
            end
            if rs~=2 then --叛军未击杀的话可以跳转到世界地图
                local attSp=LuaCCSprite:createWithSpriteFrameName("ac_ydcz_focus.png",gotoMap)
                attSp:setTouchPriority(-(self.layerNum-1)*20-3)
                attSp:setPosition(ccp(bgWidth-45,bgHeight/2))
                backBg:addChild(attSp,1)
            end
        else
            local rebelLv=rebelVo.level
            local rebelID=rebelVo.num
            local killTime=rebelVo.killTime
            local killName=rebelVo.killName
            local fleeTime=rebelVo.fleeTime
            local status=0
            if killName and killName~="" then
                status=1
            end
            local time=0
            if status==1 then
                time=killTime-G_getWeeTs(killTime)
            else
                time=fleeTime-G_getWeeTs(fleeTime)
            end

            local timeLb=GetTTFLabel(G_getTimeStr(time,2),20)
            timeLb:setAnchorPoint(ccp(0.5,0.5))
            timeLb:setPosition(ccp(65,bgHeight/2))
            backBg:addChild(timeLb,1)

            local lbWidth=230
            local nameStr=rebelVoApi:getRebelName(rebelLv,rebelID,true)
            local nameLb=G_addWrapLb(backBg, ccp(345,bgHeight/2), nameStr, G_getLS(22,18), 160, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})

            local tankId=rebelVoApi:getRebelIconTank(rebelLv,rebelID)
            local tid=(tonumber(tankId) or tonumber(RemoveFirstChar(tankId)))
            local tankSp=G_getTankPic(tid)
            if tankSp then
                local tScale=0.4
                tankSp:setScale(tScale)
                tankSp:setPosition(ccp(190,bgHeight/2))
                backBg:addChild(tankSp,1)

                local spWidth=0
                local nameLb1=GetTTFLabel(nameStr,G_getLS(20,16))
                if nameLb1:getContentSize().width>lbWidth then
                    spWidth=bgWidth/2-lbWidth/2-tankSp:getContentSize().width/2*tScale-5
                else
                    spWidth=bgWidth/2-nameLb1:getContentSize().width/2-tankSp:getContentSize().width/2*tScale-10
                end
            end

            if self.selectedTabIndex==1 then
                local killerLb=GetTTFLabel(killName,G_getLS(22,18))
                killerLb:setAnchorPoint(ccp(0.5,0.5))
                killerLb:setPosition(ccp(bgWidth-95,bgHeight/2))
                backBg:addChild(killerLb,1)
            else
                local statusStr=""
                if status==1 then
                    statusStr=getlocal("dimensionalWar_status2")
                    local statusLb=GetTTFLabel(statusStr,G_getLS(22,18))
                    statusLb:setPosition(ccp(bgWidth-95,bgHeight/2+15))
                    backBg:addChild(statusLb,1)
                    local killLb=GetTTFLabel(getlocal("alliance_rebel_kill",{killName}),G_getLS(22,18))
                    killLb:setPosition(ccp(bgWidth-95,bgHeight/2-10))
                    backBg:addChild(killLb,1)
                else
                    statusStr=getlocal("alliance_rebel_status")
                    local statusLb=GetTTFLabel(statusStr,G_getLS(22,18))
                    statusLb:setPosition(ccp(bgWidth-95,bgHeight/2))
                    backBg:addChild(statusLb,1)
                end
            end
        end
        return cell
    elseif fn=="ccTouchBegan" then
        isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        isMoved=true
    elseif fn=="ccTouchEnded"  then

    end
end

--用户处理特殊需求,没有可以不写此方法
function rebelDialog:doUserHandler()
    local index = self.selectedTabIndex + 1
    local descStr=getlocal("alliance_rebel_page_desc"..index,{rebelCfg.rewardLimit})
    if index>1 then
        local flag, endTime = playerVoApi:isRebelBuffActive()
        local leftTime = endTime - base.serverTime
        descStr=index==4 and getlocal("serverSeaWarTeam_shop_time",{GetTimeForItemStrState(leftTime)}) or getlocal("alliance_rebel_page_desc2",{rebelCfg.rewardLimit})
    end
    if self.descLb == nil then
        local descBg = G_addSp(self.bgLayer, ccp(G_SW/2,55), "seaDrillWar_myRank.png", {anchorCcp=ccp(0.5,0.5), childNum=5, layerNum=self.layerNum, touchNum=6, callFun=function()end})

        if acYdczVoApi and acYdczVoApi:isEnd() == false and playerVoApi:isRebelBuffActive() == false then

            self.descLb=G_addWrapLb(descBg, ccp(50,G_getH(descBg)/2), descStr, G_getLS(20,16), 450, {anchorCcp=ccp(0,0.5), childNum=1, lbType="left", lbTypeV="center"})

            local function gotoActiveYdcz()
                G_closeAllCommonDialog()
                activityVoApi:showAcitveMainDialog(3,"ydcz")
            end
            self.gotoYdczSp=rebelVoApi:getRebelBuffSp(descBg,ccp(G_getW(descBg)-100,G_getH(descBg)/2),2,self.layerNum,gotoActiveYdcz,0.6)
        else
            self.descLb=G_addWrapLb(descBg, ccp(G_SW/2,G_getH(descBg)/2), descStr, G_getLS(20,16), G_SW-60, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})
        end
    else
        self.descLb:setString(descStr)
    end 
    
    if self.headBg ~= nil then
        self.headBg:removeAllChildrenWithCleanup(true)
        self.headBg:removeFromParentAndCleanup(true)
        self.headBg = nil
    end
    if index > 1 then
        self.headBg=G_addScale9Sp(self.listBg, ccp(G_getW(self.listBg)/2,G_getH(self.listBg)), "newUI_bkg.png", CCRect(13, 13, 2, 2), CCSizeMake(G_SW-20, 50), {anchorCcp=ccp(0.5,1), childNum=5})

        if index == 4 then
            self.headBg:setOpacity(0)
            local flag, endTime = playerVoApi:isRebelBuffActive()
            local leftTime = endTime - base.serverTime
            if leftTime > 0 then
                G_addWrapLb(self.headBg, ccp(G_getW(self.headBg)/2,G_getH(self.headBg)/2), getlocal("rebelbuff_leftTime",{GetTimeStr(leftTime)}), G_getLS(22,18), G_getW(self.headBg)-50, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center", fColor=G_ColorRedFlower})
            end
        else
            local lbx = {60,345,525}
            for i=1,3 do
                local titleLb=GetTTFLabel(getlocal("alliance_rebel_page"..index.."_sub_title"..i),G_getLS(20,16))
                titleLb:setPosition(ccp(lbx[i],self.headBg:getContentSize().height/2))
                self.headBg:addChild(titleLb)
            end
        end
    end
    
    for index=1,self.tabNum do
        local noListLb = self.noListLbTb[index]
        if noListLb then
            if index == self.selectedTabIndex + 1 then
                local list=rebelVoApi:getRebelList(index)
                if list and SizeOfTable(list)>0 then
                    noListLb:setVisible(false)
                else
                    noListLb:setVisible(true)
                end
            else
                noListLb:setVisible(false)
            end
        end
    end
end

function rebelDialog:tick()
    if self.selectedTabIndex==0 then
        for k,v in pairs(self.leftTimeTb) do
            if v and v.lb then
                local lb=tolua.cast(v.lb,"CCLabelTTF")
                local leftTime=v.leftTime
                if leftTime and lb then
                    if leftTime>0 then
                        v.leftTime=leftTime-1
                        lb:setString(GetTimeStr(v.leftTime))
                    elseif v.id then
                        local list=rebelVoApi:getRebelList(1)
                        if list then
                            for m,n in pairs(list) do
                                if n and n.id==v.id then
                                    rebelVoApi:removeRebel(1,id)
                                    if self.tv then
                                        self.leftTimeTb={}
                                        self.tv:reloadData()
                                        self:doUserHandler()
                                    end
                                end
                            end
                        end
                        do return end
                    end
                end
            end
        end
    end
end

function rebelDialog:dispose()
    local data={key="alliance_rebel_detail"}
    eventDispatcher:dispatchEvent("allianceFunction.numChanged",data)
    self.layerNum=nil
    self.leftTimeTb={}
    self.noListLbTb={}
    self.headBg = nil

    G_rp("public/seaDrillWar/seaDrillWar")
    G_rp("public/acYdcz/acYdczImage")
end




