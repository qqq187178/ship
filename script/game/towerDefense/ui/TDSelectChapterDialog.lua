TDSelectChapterDialog=commonDialog:new()

function TDSelectChapterDialog:new(layerNum, chapterId)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.layerNum=layerNum
    self.rewardSid=3

    if chapterId==nil then
        self.diff=1
        self.chapterId=TDSelectChapterVoApi:getLastChapterIdTb(self.diff)
    else
        self.diff=chapterId>10000 and 2 or 1
        self.chapterId=chapterId
    end
    self.cInfoTb=TDSelectChapterVoApi:getChaptInfoTbByDiff(self.diff)
    self.cInfo=TDSelectChapterVoApi:getChaptInfoById(self.chapterId)
    return nc
end

function TDSelectChapterDialog:showDialog(layerNum, chapterId)
    if TDSelectChapterVoApi:isOpen()==false then
        if base.towerDefence==1 then
            tipStr = getlocal("td_lb20")
        else
            tipStr = getlocal("backstage180")
        end
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tipStr,30)
        do return end
    end
    require "luascript/script/game/towerDefense/ui/TDBagDialog"
    require "luascript/script/game/towerDefense/ui/TDTowerSp"
    require "luascript/script/game/towerDefense/ui/TDTowerTip"
    require "luascript/script/game/towerDefense/ui/TDTowerSpVo"

    G_ap("public/towerDefence/tdSelectChapter", 1, true)
    G_ap("public/towerDefence/tdChapterBkg", 1, true)

    G_ap("public/heroMinister", 1, true)
    G_ap("public/heroMinisterIcon2", 1, true)

    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/hero/heroIcons1.plist")--英雄头像
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/hero/heroIcons2.plist")

    local function callFun()
        local openDialog=TDSelectChapterDialog:new(layerNum, chapterId)
        local vd = openDialog:init("BlackAlphaBg.png",true,CCSizeMake(G_SW,G_SH),CCRect(0, 0, G_SW, G_SH),CCRect(9, 9, 2, 2),nil,nil,nil,nil,true,layerNum);
        sceneGame:addChild(vd,layerNum)

        StopBackGroundMusic()
        PlayBackGroundEffect(audioCfg.backGround)

    end
    TDSelectChapterVoApi:reqInit(callFun)
end

function TDSelectChapterDialog:initTableView()
    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end
    self.closeBtn:setPosition(9999,9999)

    G_addLb(self.bgLayer, ccp(G_SW*0.5,G_SH-40), "", G_getLS(25,20), {anchorCcp=ccp(0.5,0.5), childNum=1})


    local bkg = G_addSp_noPlist(self.bgLayer, "public/towerDefence/td_sel_bkg.jpg", ccp(0,G_SH), {anchorCcp=ccp(0,1), layerNum=self.layerNum, touchNum=3})
    local bkgW=G_getW(bkg)
    local bkgH=G_getH(bkg)
    self.selBkg=bkg

    G_addScale9Sp(self.bgLayer, ccp(0, G_SH), "td_sel_ui_bkg.png", CCRect(25,25,1,1), CCSizeMake(G_SW,50), {anchorCcp=ccp(0,1), childNum=1} )
    local function closeHandler()
        self:close()
        print("TDSelectChapterDialog:close......", playerVoApi:getTutorial(), TDGuideMgr.isFirst)
        if playerVoApi:getTutorial()<10 and TDGuideMgr.isFirst==true then
             TDGuideMgr:startNewGuid()
        end
    end
    G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW, G_SH), "", "td_sel_ui_closeBtn1.png", "td_sel_ui_closeBtn2.png", closeHandler, {anchorCcp=ccp(1,1)})

    -- show bkg
    local posTb={ccp(58,85), ccp(109,142), ccp(59,259), ccp(170,265), ccp(290,217), ccp(185,113),ccp(43,208), ccp(83,112), ccp(337,286), ccp(148,187)}
    local pos=posTb[self.chapterId%10000]
    
    local x1,y1,x2,y2=pos.x, bkgH-pos.y, 450, bkgH-160
    self.quan1=G_addSp(bkg, ccp(x1, y1), "td_sel_zq1.png", {anchorCcp=ccp(0.5,0.5)})
    E_rotateBy(self.quan1, 360, 10, {isForever=true, isRevert=true})

    self.quan2=G_addSp(bkg, ccp(x1, y1), "td_sel_zq2.png", {anchorCcp=ccp(0.5,0.5)})
    E_rotateBy(self.quan2, 360, 10, {isForever=true})

    self.cbkgImg=G_addSp(bkg, ccp(x2, y2), "td_sel_cBkg"..(self.chapterId%10000)..".jpg", {anchorCcp=ccp(0.5,0.5), childNum=3})

    local r=math.atan2(y2-y1,x2-x1)*180/math.pi
    r=r==0 and 0 or math.floor(-1*r)
    if r<0 then
        r=360+r
    end
    local disNum=math.sqrt(math.pow((y2-y1),2)+math.pow((x2-x1),2))
    local lineSp=G_addSp(bkg, ccp(x1, y1), "td_sel_line.png", {anchorCcp=ccp(0,0)})
    lineSp:setScaleX(disNum/G_getW(lineSp))
    lineSp:setRotation(r)
    self.lineSp=lineSp

    -- star
    self:initRewardTv(bkg)

    -- diff
    self.diffLb=nil
    local function diffFun()
        self.diff=self.diff==1 and 2 or 1
        local lastCid=TDSelectChapterVoApi:getLastChapterIdTb(self.diff)
        self:resetChapter(self.diff, lastCid)
    end
    local sx=450
    local sy=120
    local diffSp=G_addScale9Sp(bkg, ccp(550, 20), "td_sel_selbkg.png", CCRect(15,15,1,1), CCSizeMake(150, 45), {anchorCcp=ccp(0.5,0), layerNum=self.layerNum, callFun=diffFun, touchNum=6} )
    G_addSp(diffSp, ccp(G_getW(diffSp), G_getH(diffSp)*0.5), "td_sel_sj.png" , {anchorCcp=ccp(1,0.5)})
    self.diffLb=G_addLb(diffSp, ccp((G_getW(diffSp)-30)*0.5, G_getH(diffSp)*0.5), getlocal("td_lb10"), G_getLS(20,16), {anchorCcp=ccp(0.5,0.5)})

    -- bag
    local function refreshFun()
        self:checkLock()
    end
    local function bagFun()
        local td = TDBagDialog:new()
        td:init(self.layerNum+1, self.lockRedTb, refreshFun)
    end
    G_addBtn(bkg, self.layerNum, ccp(350,20), getlocal("td_lb12"), "td_sel_btn2.png", "td_sel_btn2.png", bagFun, {anchorCcp=ccp(0,0), touchNum=6, scale=1.1})

    -- 挂机奖励领取的入口按钮
    local botH = self:addRewardGetBtn()
    self.tvW=G_SW
    self.tvH=G_SH-410-botH
    local len=SizeOfTable(self.cInfoTb)
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer, ccp(0,botH), self.layerNum, CCSizeMake(self.tvW, self.tvH), callFun, callFun2, 132, len)

    self:resetChapter(self.diff, self.chapterId)
    self:checkLock()

    local state,taskCfg,step = chapterTaskVoApi:getGuideState()
    if state == "end" and taskCfg.type == "jq19" then
        local unLockNum = 0
        for i = 1, len, 1 do
            if TDSelectChapterVoApi:getChaptInfoById(i).isLock == false then
                unLockNum = i
            end
        end
        if taskCfg.num[1] > 10000 then
            chapterTaskVoApi:setGuideState(true,taskCfg,2)
            chapterTaskVoApi:startCurStep()
        else
            self.tv:recoverToRecordPoint(ccp(0,G_SH-540-132*(len-unLockNum)))
        end
        
        -- self.tv:recoverToRecordPoint(ccp(0,G_SH-540-132*(len-5)))
    end
    
    return self.bgLayer
end

function TDSelectChapterDialog:addRewardGetBtn()
    -- do return 0 end -- todo

    if self.btnBg and tolua.cast(self.btnBg, "LuaCCScale9Sprite") then
        self.btnBg:removeFromParentAndCleanup(true)
        self.btnBg = nil
    end
    local btnBgH = 110
    local btnBg = G_addScale9Sp(self.bgLayer, ccp(0, 0), "newUI_bkg.png", CCRect(25,25,1,1), CCSizeMake(G_SW, btnBgH), {anchorCcp=ccp(0, 0), childNum=2})
    self.btnBg = btnBg

    -- 可收集奖励的最低通关要求限制
    local needLv = TDSelectChapterVoApi:getHookNeedMinLv()
    -- 当前通关总数量
    local curLv = TDSelectChapterVoApi:getTotalPassLevel()
    local btnEnabled = false
    local lbPos = ccp(G_getW(btnBg)/2, G_getH(btnBg)/2 + 20)
    local descStr = ""
    if curLv < needLv then
        descStr = getlocal("towerDefence_lbHook_desc1", {getlocal("td_sel_lb"..needLv)})
    else
        local collectTime = TDSelectChapterVoApi:getTotalCollectTime() -- 当前已经收集奖励的时间
        local maxInterval = TDSelectChapterVoApi:getConfig("hookMaxTime")
        if collectTime >= maxInterval then
            collectTime = maxInterval
        end
        local timeStr = GetTimeStrForFleetSlot(collectTime)
        descStr = getlocal("towerDefence_lbHook_desc2", {timeStr})
        
        btnEnabled = true
    end
    self.descLb = G_addLb(btnBg, lbPos, descStr, G_getLS(20, 18), {anchorCcp=ccp(0.5, 0), childNum=1})

    -- 领奖按钮
    local function showRewardSD()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        -- 领奖回调
        local function getCallBack()
            self:addRewardGetBtn()
        end

        -- 奖励展示弹板
        TDSelectChapterVoApi:showRewardCollectSD(self.layerNum+1, getCallBack)
    end
    local rewardBtn = G_addBtn(btnBg, self.layerNum, ccp(G_getW(btnBg)/2, G_getH(btnBg)/2 - 15), getlocal("towerDefence_lbHook_btn"), "newUI_btn2.png", "newUI_btn2.png", showRewardSD, {anchorCcp=ccp(0.5, 0.5)})
    self.rewardBtn = rewardBtn
    self.rewardBtn:setEnabled(btnEnabled)
    return btnBgH
end

function TDSelectChapterDialog:tick()
    if self.descLb and tolua.cast(self.descLb, "CCLabelTTF") then
        local needLv = TDSelectChapterVoApi:getHookNeedMinLv()
        -- 当前通关数量
        local curLv = TDSelectChapterVoApi:getTotalPassLevel()
        if curLv < needLv then
            do return end
        else
            local collectTime = TDSelectChapterVoApi:getTotalCollectTime()
            local maxInterval = TDSelectChapterVoApi:getConfig("hookMaxTime")
            if collectTime >= maxInterval then
                collectTime = maxInterval
            end
            local descStr = ""
            local timeStr = GetTimeStrForFleetSlot(collectTime)
            local descStr = getlocal("towerDefence_lbHook_desc2", {timeStr})
            self.descLb:setString(descStr)
            self.rewardBtn:setEnabled(true)
        end
    end
end

function TDSelectChapterDialog:checkLock()
    self.lockRedTb={}
    for k,v in pairs(towerDefenceCfg.casemateList) do
        if v.needShip then
            local shipId=tonumber(RemoveFirstChar(v.needShip[1]))
            local hasNum=tankVoApi:getTankCountByItemId(shipId)
            local lockTb=TDSelectChapterVoApi:getTowerLockTb()
            local isOpen=lockTb and lockTb[k]==1

            if hasNum>=v.needShip[2] and isOpen==false then
                table.insert(self.lockRedTb, v.cid)
            end
        end
    end
    if #self.lockRedTb>0 and self.lockRedSp==nil then
        self.lockRedSp=G_addSp(self.selBkg, ccp(465, 60), "IconTip.png" , {anchorCcp=ccp(0.5,0.5)})
    elseif self.lockRedSp~=nil then
        self.lockRedSp:removeFromParentAndCleanup(true)
        self.lockRedSp=nil
    end
end

function TDSelectChapterDialog:initRewardTv(bkg)
    local tvW=254
    local tvH=120
    local isTvMoved=false
    local function eventHandler(handler,fn,index,cel)
        if fn=="numberOfCellsInTableView" then     
            return 1
        elseif fn=="tableCellSizeForIndex" then
            return  CCSizeMake(tvW, tvH)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            local bkg = G_addScale9Sp(cell, ccp(0, 0), "td_qh_bkg.png", CCRect(50,50,1,1), CCSizeMake(tvW, tvH), {anchorCcp=ccp(0,0)} )
            local function clkTabFun(a,b,tag)
                if tag==self.rewardSid then
                    return
                end
                self.rewardSid=tag
                self.rewardTv:reloadData()
            end

            for i=1,3 do
                local sx=4+83*(i-1)
                local sy=G_getH(bkg)-3
                local rPic=i==self.rewardSid and "td_qh_btn1.png" or "td_qh_btn2.png"
                local rSp=G_addSp(bkg, ccp(sx, sy), rPic , {anchorCcp=ccp(0,1), layerNum=self.layerNum, callFun=clkTabFun, tag=i, touchNum=6})
                local psTb={{0.5}, {0.3, 0.7}, {0.25, 0.5, 0.75}}
                local starPic=self.cInfo.starNum<i and "td_sel_star2.png" or "td_sel_star1.png"
                for j=1,i do
                    G_addSp(rSp, ccp(psTb[i][j]*83, 14), starPic, {anchorCcp=ccp(0.5,0.5), scale=0.6})
                end
            end
            local rw=70
            local midw=15
            local rdTb=self.cInfo.cfg.r[self.rewardSid]
            local rTb=FormatItem(rdTb, true, true)
            local ix=G_getCenterSx(tvW, rw, #rTb, midw)
            for k,v in pairs(rTb) do
                if v.type == "p" and v.id ~= nil and tonumber(v.id) >= 701 and tonumber(v.id) <= 790 then--石箱
                    local function showInfoHandler(hd,fn,idx)
                        require "luascript/script/componet/propInfoDialog"
                        propInfoDialog:create(sceneGame,v,self.layerNum+2)
                    end
                    local rw=60
                    local x1=ix+(rw+midw)*(k-1)+10+10
                    local y1=15+rw*0.5
                    local iconBkg=G_addSp(bkg, ccp(x1, y1), v.iconbg, {layerNum=self.layerNum+1, touchNum=6, callFun=showInfoHandler, anchorCcp=ccp(0.5,0.5)})
                    local icon=G_addSp(bkg, ccp(x1, y1), v.pic, {layerNum=self.layerNum+1, touchNum=6, callFun=showInfoHandler, anchorCcp=ccp(0.5,0.5)})
                    local iconScale=rw/G_getW(icon)
                    iconBkg:setScale((rw+10)/G_getW(iconBkg))
                    icon:setScale(iconScale)

                    local numLb=GetTTFLabel("x"..FormatNumber(v.num),18)
                    numLb:setAnchorPoint(ccp(1,0))
                    numLb:setScale(1/iconScale)
                    numLb:setPosition(icon:getContentSize().width-0,0)
                    icon:addChild(numLb)
                else
                    G_addItem(bkg, self.layerNum, ccp(ix+(rw+midw)*(k-1), 10), rw, v, {anchorCcp=ccp(0.5,0), touchNum=6, isShowNum=true, numSize=16})
                end
            end

            return cell
        elseif fn=="ccTouchBegan" then
            isTvMoved=false
            return true
        elseif fn=="ccTouchMoved" then
            isTvMoved=true
        elseif fn=="ccTouchEnded"  then
           
        end
    end
    local function callback( ... )
        return eventHandler(...)
    end
    local hd=LuaEventHandler:createHandler(callback)
    self.rewardTv=LuaCCTableView:createHorizontalWithEventHandler(hd,CCSizeMake(tvW,tvH),nil)
    self.rewardTv:setPosition(ccp(10,10))
    -- self.rewardTv:setTableViewTouchPriority(-(self.layerNum-1)*20-8)
    bkg:addChild(self.rewardTv,2)
    self.rewardTv:setMaxDisToBottomOrTop(120)
end

function TDSelectChapterDialog:resetChapter(diff, chapterId, noGoto)
    self.diff=diff
    self.chapterId=chapterId
    self.cInfoTb=TDSelectChapterVoApi:getChaptInfoTbByDiff(diff)

    if self.quan1 and self.quan2 then
        local posTb={ccp(58,85), ccp(109,142), ccp(59,259), ccp(170,265), ccp(290,217), ccp(185,113),ccp(43,208), ccp(83,112), ccp(337,286), ccp(148,187)}
        local pos=posTb[self.chapterId%10000]
        local x1,y1,x2,y2=pos.x, G_getH(self.selBkg)-pos.y, 450, G_getH(self.selBkg)-160
        self.quan1:setPosition(x1, y1)
        self.quan2:setPosition(x1, y1)

        if self.lineSp then
            self.lineSp:removeFromParentAndCleanup(true)
            self.lineSp=nil
        end
        
        local r=math.atan2(y2-y1,x2-x1)*180/math.pi
        r=r==0 and 0 or math.floor(-1*r)
        if r<0 then
            r=360+r
        end

        local disNum=math.sqrt(math.pow((y2-y1),2)+math.pow((x2-x1),2))
        local lineSp=G_addSp(self.selBkg, ccp(x1, y1), "td_sel_line.png", {anchorCcp=ccp(0,0)})
        lineSp:setScaleX(disNum/G_getW(lineSp))
        lineSp:setRotation(r)
        self.lineSp=lineSp
    end

    self.cInfo=TDSelectChapterVoApi:getChaptInfoById(self.chapterId)

    local diffStr=diff==1 and "td_lb10" or "td_lb11"
    self.diffLb:setString(getlocal(diffStr))

    self.cbkgImg:initWithSpriteFrameName("td_sel_cBkg"..(self.chapterId%10000)..".jpg")

    self.rewardTv:reloadData()

    if noGoto==nil then
        self:gotoCell()
    else
        if self.tv then
            local curPos=self.tv:getRecordPoint()
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(curPos)
        end
    end
end

function TDSelectChapterDialog:gotoCell()
    if self.tv then
        self.tv:reloadData()
        local curPos=self.tv:getRecordPoint()
        local tvLen=SizeOfTable(self.cInfoTb)
        local targetIdx=tvLen-self.chapterId%10000
        local targetY=-targetIdx*132+self.tvH*0.5-132*0.5
        local minY=-tvLen*132+self.tvH
        local maxY=0
        curPos.y=math.max(minY, math.min(maxY, targetY))
        self.tv:recoverToRecordPoint(curPos)
    end
end

function TDSelectChapterDialog:canDrawReward(chapterId)
    return TDSelectChapterVoApi:canDrawReward(chapterId, self.diff)
end

function TDSelectChapterDialog:tvHandler(cell,idx,cellH)
    local chapterId=self.diff==1 and idx+1 or 10000+idx+1
    local cInfo=TDSelectChapterVoApi:getChaptInfoById(chapterId)
    local isLock=cInfo.isLock

    local function gotoFun(tag)
        if isLock==false then
            local function realSwitchSubTab(fn, data)
                local ret, sData = base:checkServerData(data)
                if ret == true and sData.data.towerDefence then
                    TDSelectChapterVoApi:update(sData.data.towerDefence)
                    
                    require "luascript/script/game/towerDefense/core/TDMapScene"
                    TDMapScene:showDialog(self.layerNum, tag)

                    StopBackGroundMusic()
                    PlayBackGroundEffect(audioCfg.battleGround)
                end
            end
            local towerIdTb=TDSelectChapterVoApi:getUseTowerb()
            local isSet=true
            for k,v in pairs(towerIdTb) do
                if v and v>0 then
                else
                    isSet=false
                end
            end
            if isSet==true then
                socketHelper:towerDefence_start(tag%10000, self.diff, realSwitchSubTab)
            else
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("td_lb7"),30)
            end
        end
    end

    local function selectFun(a,b,tag)
        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            if self:canDrawReward(tag)==true then
                local function realSwitchSubTab(fn, data)
                    local ret, sData = base:checkServerData(data)
                    if ret == true and sData.data.towerDefence then
                        TDSelectChapterVoApi:update(sData.data.towerDefence)
                        FormatItem2(sData.data.reward, true, true)
                        self:resetChapter(self.diff, self.chapterId, true)
                    end
                end
                socketHelper:towerDefence_reward(tag%10000, self.diff, realSwitchSubTab)
            elseif tag~=self.chapterId then
                self:resetChapter(self.diff, tag, true)
            end
        end
    end
    local function selectFun2(tag)
        selectFun(nil,nil, tag)
    end
    local bkg = G_addScale9Sp(cell, ccp(8, 8), self.diff==1 and "td_sel_cellBkg1.png" or "td_sel_cellBkg2.png", CCRect(50,40,1,1), CCSizeMake(624,120), {anchorCcp=ccp(0,0), layerNum=self.layerNum, callFun=selectFun, tag=chapterId, touchNum=2} )
    G_addSp(bkg, ccp(0, 0), "td_sel_c"..chapterId..".jpg", {anchorCcp=ccp(0,0)} )
    local bkgW=G_getW(bkg)
    local bkgH=G_getH(bkg)

    if chapterId==self.chapterId and isLock==false then
        G_addScale9Sp(bkg, ccp(bkgW*0.5, bkgH*0.5), "td_sel_kuang.png", CCRect(66,66,1,1), CCSizeMake(bkgW+12, bkgH+12), {anchorCcp=ccp(0.5,0.5)})
    end

    G_addWrapLb(bkg, ccp(260, bkgH*0.8), getlocal("td_sel_lb"..chapterId, {chapterId}), G_getLS(22,18), 280, {anchorCcp=ccp(0,0.5), fColor=G_ColorEquipBlue, lbType="left"})

    G_addWrapLb(bkg, ccp(260, bkgH*0.4), getlocal("td_sel_desc"..chapterId), G_getLS(20,16), 360, {anchorCcp=ccp(0.5,0.5), lbType="center"})

    if self:canDrawReward(chapterId)==true then
        local boxSp=G_addBtn(bkg, self.layerNum, ccp(bkgW-35,bkgH*0.5), "", "td_sel_box3.png", "td_sel_box3.png", selectFun2, {tag=chapterId, anchorCcp=ccp(1,0.5)})
        G_addOneEff(boxSp, ccp(G_getW(boxSp)*0.5, G_getH(boxSp)*0.5), 8, "td_sel_boxEff", {anchorCcp=ccp(0.5,0.5), delay=0.1, isOne=false, childNum=2})
    elseif chapterId==self.chapterId and isLock==false then
        G_addBtn(bkg, self.layerNum, ccp(bkgW-35,bkgH*0.4), getlocal("td_lb4"), "td_sel_btn1.png", "td_sel_btn1.png", gotoFun, {anchorCcp=ccp(1,0.5), tag=chapterId})

        local starX = bkgW-200
        for i=1,3 do
            local starPic=i<=cInfo.starNum and "td_sel_star1.png" or "td_sel_star2.png"
            G_addSp(bkg, ccp(10+starX+38*i,bkgH*0.8), starPic , {anchorCcp=ccp(0,0.5)})
        end
    else
        -- star
        local starX = bkgW-200
        for i=1,3 do
            local starPic=i<=cInfo.starNum and "td_sel_star1.png" or "td_sel_star2.png"
            G_addSp(bkg, ccp(starX+38*i,bkgH*0.5), starPic , {anchorCcp=ccp(0,0.5)})
        end
    end
    

    -- mask
    if isLock==true then
        local maskSp=G_addScale9Sp(cell, ccp(8, 8), "BlackBg.png", CCRect(2, 2, 2, 2), CCSizeMake(bkgW, bkgH), {anchorCcp=ccp(0,0), layerNum=self.layerNum, callFun=function()end, touchNum=2, opacity=200} )
        local needStr=""
        local needLb1=getlocal("td_lb16", {cInfo.cfg.preLv<10000 and getlocal("td_lb10") or getlocal("td_lb11"), getlocal("td_sel_lb"..cInfo.cfg.preLv)})
        local needLb2=getlocal("td_lb17", {cInfo.cfg.needPlayerLv})
        local preInfo=TDSelectChapterVoApi:getChaptInfoById(cInfo.cfg.preLv)
        if preInfo and preInfo.starNum<1 then
            needStr=needLb1
        end
        if playerVoApi:getPlayerLevel()<cInfo.cfg.needPlayerLv then
            if preInfo and preInfo.starNum<1 then
                needStr=needStr..". "..needLb2
            else
                needStr=needStr..needLb2
            end
        end
        G_addWrapLb(maskSp, G_getC(maskSp), getlocal("td_lb9", {needStr}), G_getLS(20,18), G_SW-60, {anchorCcp=ccp(0.5,0.5), fColor=G_ColorRed, lbType="center"})
    end
end

function TDSelectChapterDialog:dispose()
    G_rp("public/towerDefence/tdSelectChapter", 1)
    G_rp("public/towerDefence/tdChapterBkg", 1)

    G_rp("public/heroMinister", 1)
    G_rp("public/heroMinisterIcon2", 1)

    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/hero/heroIcons1.plist")--英雄头像
    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/hero/heroIcons2.plist")
    self.diff=1
    self.chapterId=1
    self.timeLb = nil
    self.rewardBtn = nil
    self.btnBg = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self.rewardSid=3
    self=nil
end




