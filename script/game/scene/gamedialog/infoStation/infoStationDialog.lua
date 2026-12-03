infoStationDialog=commonDialog:new()

function infoStationDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.spyBoxTimeLbTb = {}

    return nc
end

function infoStationDialog:dispose()
    G_rp("public/infoStation")
    if spyVoApi:isOpen() == true then
        G_rp("public/spy/spyInfostationImage")
    end
    self.canTick=nil
    self.spyBoxTimeLbTb = nil
    self=nil
end

function infoStationDialog:initTableView()
    self.rNum=0
    G_ap("public/infoStation")
    if spyVoApi:isOpen() == true then
        G_ap("public/spy/spyInfostationImage")
    end

    local curH=math.floor((base.serverTime-G_getWeeTs(base.serverTime))/3600)
    G_setCache("infoStation_build_tip_time", tostring(infoStationVoApi:getNextH(curH)))

    self.bgLayer:setTouchPriority(-(self.layerNum-1) * 20 - 1)
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end

    -- 跳转活动的按钮
    local vo_yzrq = activityVoApi:getActivityVo("yzrq")
    if vo_yzrq and activityVoApi:isStart(vo_yzrq) then
        local function jumpToAC()
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            acYzrqVoApi:showDialog(self.layerNum+1)
            -- self:close()
        end
        G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW-50, 280), "", "ac_yzrq_enter.png","ac_yzrq_enter.png", jumpToAC, {anchorCcp=ccp(0.5, 0.5), touchNum=5, childNum=2})
    end

    local bkgSp=G_addSp(self.bgLayer, ccp(G_SW*0.5, G_SH-80), "infoStation_bkg.jpg", {anchorCcp=ccp(0.5,1), childNum=1})
    self.effSp=G_addSp(self.bgLayer, ccp(G_SW*0.5, G_SH-80-356), "infoStation_ldsg.png", {anchorCcp=ccp(0.5,0.5), childNum=100, opacity=210})
    E_rotateBy(self.effSp, 360, 3, {isForever=true})
    -- self.effSp:setRotation(-60)

    G_addScale9Sp(self.bgLayer, ccp(0,0), "infoStation_bkg6.png", CCRect(320, 25, 1, 1), CCSizeMake(G_SW, 240), {anchorCcp=ccp(0,0), childNum=1} )   

    local function infoFun()
        local tabStr={"\n",getlocal("infoStation_info8"),"\n",getlocal("infoStation_info7"),"\n",getlocal("infoStation_info6"),"\n",getlocal("infoStation_info5"),"\n",getlocal("infoStation_info4"),"\n",getlocal("infoStation_info3"),"\n",getlocal("infoStation_info2"),"\n",getlocal("infoStation_info1"),"\n"}
        local sd=smallDialog:new()
        local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,22)
        sceneGame:addChild(dialogLayer,self.layerNum+1)
        dialogLayer:setPosition(ccp(0,0))
    end
    G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW-20, G_SH-90), "", "BtnInfor.png","BtnInfor_Down.png", infoFun, {anchorCcp=ccp(1,1), touchNum=5, scale=1.2})

    local nextTimeStr=infoStationVoApi:getNextRefreshTime()
    self.nextTimeLb=G_addLb(self.bgLayer, ccp(G_SW*0.5, G_SH-100), getlocal("infoStation_hsx", {nextTimeStr}), G_getLS(22,18), {anchorCcp=ccp(0.5,0.5), fColor=ccc3(255,206,123)})

    local function callBack(...)
         return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW, G_SH-80),nil)
    self.bgLayer:addChild(self.tv,5)
    self.tv:setPosition(ccp(0,0))
    self.tv:setAnchorPoint(ccp(0,0))
    -- self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    -- self.tv:setMaxDisToBottomOrTop(120)

    self.canTick=true
end

function infoStationDialog:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return 1
  elseif fn=="tableCellSizeForIndex" then
    return  CCSizeMake(G_SW, G_SH-80)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    self:initMap(cell)
    self:initBottom(cell)

    return cell
  elseif fn=="ccTouchBegan" then
    self.isMoved=false
    return true
  elseif fn=="ccTouchMoved" then
    self.isMoved=true
  elseif fn=="ccTouchEnded"  then
   
  end
end

function infoStationDialog:initMap(cell)
    self.rTb={}
    local vo=infoStationVoApi:getVo()
    local cx=G_SW*0.5
    local cy=G_SH-80-356
    local px=playerVoApi:getMapX()
    local py=playerVoApi:getMapY()

    local function refreshFun()
        self:refreshUI()
    end
    local function showInfoFun(a,b,tag)
        self.ridx=tag
        local isYzrqBoss = (tag > #vo.rinfo)
        local showTag = tag
        if isYzrqBoss == true then
            showTag = tag - #vo.rinfo
        end
        infoStationVoApi:showMInfoPanel(self.layerNum+1, showTag, nil, refreshFun, isYzrqBoss)
    end

    local ms=infoStationVoApi:getMapS()
    for k,v in pairs(vo.allInfo) do
        local isOver=v[1]==1
        local cType=v[2][1] --1小怪 2宝藏 3小游戏 4集结 5异种入侵活动产出
        local npcId=v[2][2]
        local posTb=v[2][3] --pos
        local quality=v[2][6]
        local isDrawEd=v[3]==1 --是否领取过奖励 0未领取 1已领取

        local sx=cx+(posTb[1]-px)*ms
        local sy=cy+(posTb[2]-py)*ms

        local x1,y1,x2,y2=G_getPx(self.effSp), G_getPy(self.effSp), sx, sy
        local r=math.atan2(y2-y1,x2-x1)*180/math.pi

        r=r==0 and 0 or math.floor(-1*r)
        if r<0 then
            r=360+r
        end
        r=(r+90)%360

        local qualityBgStr = "infoStation_y"..quality..".png"
        if cType == 5 then
            qualityBgStr = "infoStation_yzrq0.png"
            if isDrawEd==false and isOver==true then
                qualityBgStr = "infoStation_yzrq1.png"
            end
        end

        local sp=G_addSp(cell, ccp(sx, sy), qualityBgStr, {anchorCcp=ccp(0.5,0.5), layerNum=self.layerNum+1, touchNum=2, callFun=showInfoFun, tag=k})
        G_addSp(sp, getCenterPoint(sp), "infoStation_fightIcon"..cType..".png", {anchorCcp=ccp(0.5,0.5), childNum=3})
        -- G_addLb(sp, ccp(0,0), r, 35, {anchorCcp=ccp(0,0), fColor=colorRed})

        if self.ridx and self.ridx==k then
            self.ridx=nil
            sp:setScale(0.2)
            E_scaleTo(sp, 1.2, 0.5)
            E_scaleTo(sp, 1, 0.1, nil, 0.5)
        end

        if isDrawEd==false and isOver==true then
            r=380 --如果可领取状态，不播放特效，角度变成360之外
            G_addSp(sp, G_getC(sp), qualityBgStr, {anchorCcp=ccp(0.5,0.5), layerNum=self.layerNum+1, touchNum=2, callFun=showInfoFun, tag=k, childNum=2})
            -- G_addOneEff(sp, G_getC(sp), 12, "infoStation_overEff", {blendInfo={GL_SRC_ALPHA, GL_ONE}, childNum=1})
            if cType ~= 5 then
                G_addSp(sp, G_getC(sp), "infoStation_over.png", {anchorCcp=ccp(0.5,0.5), childNum=1})
            else
                G_addOneEff(sp, G_getC(sp), 15, "infoStation_glowYzrq_", {blendInfo={GL_SRC_ALPHA, GL_ONE}, childNum=4,startIdx=0})
            end
        elseif isDrawEd==true then
            sp:setPosition(9999,9999)
        end

        table.insert(self.rTb, {r, false, sp, cType})
    end

    if spyVoApi:isOpen() == true then
        -- 显示情报点
        if spyVoApi:checkNoSpy() == false then
            local function clickSpyBox(p1,p2,tag)
                if G_checkClickEnable()==false then
                    do return end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                spyVoApi:showInfoStationSD(self.layerNum+2,self,nil,tag)
            end
            local posTb = {ccp(50,G_SH-683),ccp(93,G_SH-743),ccp(170,G_SH-765)}
            local list = spyVoApi:getInformationList()
            for k, v in pairs(list) do
                if posTb[k] then
                    local rNum = math.random(0,4)
                    local boxCfg = spyVoApi:getCfg("box")[v[1]]
                    posTb[k].y = posTb[k].y + G_is5x(0,120)
                    local sp=G_addSp(cell, ccp(posTb[k].x+rNum*math.pow(-1,rNum), posTb[k].y+rNum*math.pow(-1,rNum)), "spy_taskIconBg"..boxCfg.boxcolor..".png", {anchorCcp=ccp(0.5,0.5), layerNum=self.layerNum+1, touchNum=2, callFun=clickSpyBox, tag=v[7]})
                    G_addSp(sp, G_getC(sp), "spy_taskIcon1.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})

                    local status, leftTime = spyVoApi:getInformationStatus(v)
                    if status == 1 then
                        local leftTimeLb = G_addLb(sp, ccp(G_getW(sp)/2,5), GetTimeStrForFleetSlot(leftTime), 18, {anchorCcp=ccp(0.5,1), childNum=1})
                        self.spyBoxTimeLbTb[tostring(v[7])] = leftTimeLb
                    elseif status == 2 then
                        G_addLb(sp, ccp(G_getW(sp)/2,5), getlocal("daily_scene_get"), G_getLS(18,16), {anchorCcp=ccp(0.5,1), childNum=1, fColor=G_ColorEquipGreen})
                    end
                end
            end
        end

        local posTb2 = {ccp(500,G_SH-730),ccp(560,G_SH-755)}
        local spyList = spyVoApi:getCanArrestSpyList()
        for k, v in pairs(spyList) do
            local spyCfg = spyVoApi:getSpyCfg(v)
            if spyCfg then
                local function clickArrest()
                    if G_checkClickEnable()==false then
                        do return end
                    else
                        base.setWaitTime=G_getCurDeviceMillTime()
                    end
                    PlayEffect(audioCfg.mouseClick)
                    spyVoApi:showInfoStationSD(self.layerNum+2,self,v)
                end
                posTb2[k].y = posTb2[k].y + G_is5x(0,100)
                -- 显示间谍
                local rNum = math.random(0,4)
                local sp=G_addSp(cell, ccp(posTb2[k].x+rNum*math.pow(-1,rNum), posTb2[k].y+rNum*math.pow(-1,rNum)), "spy_taskIconBg"..(spyCfg.quality)..".png", {anchorCcp=ccp(0.5,0.5), layerNum=self.layerNum+1, touchNum=2, callFun=clickArrest, scale=1.35})
                G_addSp(sp, G_getC(sp), "spy_taskIcon2.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
            end
        end
        
        local function showBox()
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            spyVoApi:showAllianceBoxSD(self.layerNum+2,self)
        end
        self.spyBoxBtnItem = G_addBtn(cell, self.layerNum, ccp(0,0), "", "spy_boxIcon.png","spy_boxIcon.png", showBox, {})
        self.spyBoxBtnItem:setAnchorPoint(ccp(0.5,0.5))
        self.spyBoxBtnItem:setPosition(50, 300)
        self.spyBoxNumLb = G_addLb(self.spyBoxBtnItem, ccp(G_getW(self.spyBoxBtnItem)/2,5), getlocal("ac_redbagback_lb3",{spyVoApi:getRewardBoxLeftNum(),spyVoApi:getCfg("unionget")}), 22, {anchorCcp=ccp(0.5,1), childNum=1, lbType="center", lbTypeV="top"})

        if spyVoApi:checkBoxShowRedPoint() == true then
            G_addRedPointSp(self.spyBoxBtnItem,ccp(63,57))
        end

    end
end

function infoStationDialog:refreshSpyBoxNumLb()
    if G_isNull(self.spyBoxNumLb) == false then
        self.spyBoxNumLb:setString(getlocal("ac_redbagback_lb3",{spyVoApi:getRewardBoxLeftNum(),spyVoApi:getCfg("unionget")}))
    end
end

function infoStationDialog:initBottom(cell)
    local vo=infoStationVoApi:getVo()
    local bkgW=560
    local bkgH=260
    local infoBkg=G_addScale9Sp(cell, ccp(5,115), "infoStation_bkg5.png", CCRect(12, 12, 1, 1), CCSizeMake(630, 105), {anchorCcp=ccp(0,0)} )  
    G_addSp(infoBkg, ccp(20, 55), "infoStation_ld.png", {anchorCcp=ccp(0,0.5), scale=0.6})
    G_addLb(infoBkg, ccp(120,75), getlocal("infoStation_lddj", {vo.level}), G_getLS(22,18), {anchorCcp=ccp(0,0.5)})

    local curNum,maxNum=infoStationVoApi:getLDPro()
    local proStr=curNum>=maxNum and getlocal("infoStation_mInfo_max") or math.min(curNum,maxNum).."/"..maxNum
    G_addPro(infoBkg, ccp(120, 30), "newUI_pro.png", "newUI_proBkg.png", curNum, maxNum, {proStr=proStr})
    local function infoFun()
        infoStationVoApi:showLdInfoPanel(self.layerNum)
    end
    G_addBtn(infoBkg, self.layerNum, ccp(560, 55), "", "BtnInfor.png","BtnInfor_Down.png", infoFun, {anchorCcp=ccp(0.5,0.5)})

    local maxNum=infoStationCfg.radarList[vo.level].limit*4
    local curNum=maxNum-vo.limit
    G_addLb(infoBkg, ccp(620,G_getH(infoBkg)-5), getlocal("infoStation_new_num", {curNum, maxNum}), 18, {anchorCcp=ccp(1,1)})


    local infoBkg2=G_addScale9Sp(cell, ccp(5,5), "infoStation_bkg5.png", CCRect(12, 12, 1, 1), CCSizeMake(630, 105), {anchorCcp=ccp(0,0)} )  
    G_addSp(infoBkg2, ccp(20, 55), "infoStation_qb.png", {anchorCcp=ccp(0,0.5), scale=0.6})
    G_addLb(infoBkg2, ccp(120,55), getlocal("infoStation_qbzqd", {vo.alv}), G_getLS(22,18), {anchorCcp=ccp(0,0.5)})

    local function refreshFun()
        self:refreshUI()
    end
    local function goToFun()
        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            infoStationVoApi:showTsInfoPanel(self.layerNum, refreshFun)
        end
    end

    local vo=infoStationVoApi:getVo()
    local curCfg=infoStationCfg.diffList[vo.alv+1]
    if curCfg then
        G_addBtn(infoBkg2, self.layerNum, ccp(530, 50), getlocal("infoStation_ts"), "newUI_btn1.png", "newUI_btn1.png", goToFun, {anchorCcp=ccp(0.5,0.5), touchNum=2})
        if vo.aexp>=curCfg.typeValue[2] then
            G_addSp(infoBkg2, ccp(600,70), "newNumBg.png", {anchorCcp=ccp(0.5,0.5), scale=1.2})
        end
    else
        G_addLb(infoBkg2, ccp(620, 50), getlocal("infoStation_max"), G_getLS(22,18), {anchorCcp=ccp(1,0.5)})
    end
end

function infoStationDialog:refreshUI()
    if self:checkCanRefresh() == false then
        do return end
    end
    if self.tv then
        self.tv:reloadData()
    end
end

function infoStationDialog:fastTick()
    if self:checkCanRefresh() == false then
        do return end
    end
    if self.canTick==nil or self.canTick==false or self.rTb==nil or self.effSp==nil or self.rNum==nil then
        do return end
    end
    local rNum=self.effSp:getRotation()%360
    local isZ=self.rNum>rNum --如果上一次的大于现在的说明下一圈了
    self.rNum=rNum
    for k,v in pairs(self.rTb) do
        if self:checkCanRefresh() == false then
            do return end
        end
        if v and v[1] and v[3] then
            -- 如果进入新的一圈，从新开始计算
            if isZ==true then
                self.rTb[k][2]=false
            end
            -- 如果当前角度大于目标点角度了，并且没有播放过动画，播放一次
            local isPass=rNum>v[1]
            if isPass==true and v[2]==false then
                self.rTb[k][2]=true
                G_addOneEff(v[3], G_getC(v[3]), 12, "infoStation_overEff", {blendInfo={GL_SRC_ALPHA, GL_ONE}, childNum=1, isOne=true})
            end
        end
    end
end

function infoStationDialog:tick()
    if self:checkCanRefresh() == false then
        do return end
    end
    if self.canTick==nil or self.canTick==false then
        do return end
    end

    local nextTimeStr=infoStationVoApi:getNextRefreshTime()
    self.nextTimeLb:setString(getlocal("infoStation_hsx", {nextTimeStr}))

    local zeroNum=G_getWeeTs(base.serverTime)
    if base.serverTime-zeroNum>3*3600 and base.serverTime-zeroNum<infoStationCfg.refreshTime[1]*3600 then
        if self.tipsBkg==nil then
            self.tipsBkg=G_addScale9Sp(self.bgLayer, ccp(0, G_SH*0.6), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, 200), {anchorCcp=ccp(0,0.5), childNum=100} )
            G_addWrapLb(self.tipsBkg, ccp(20,G_getH(self.tipsBkg)*0.5), getlocal("infoStation_clockTip"), 22, 600, {anchorCcp=ccp(0,0.5), childNum=2, lbType="center"})

            for k,v in pairs(self.rTb) do
                if v and v[3] then
                    v[3]:setPosition(99999,99999)
                end
            end
        end
    elseif self.tipsBkg then
        self.tipsBkg:removeFromParentAndCleanup(true)
        self.tipsBkg=nil
    end

    if self.spyBoxTimeLbTb then
        for k, v in pairs(self.spyBoxTimeLbTb) do
            if G_isNull(v) == false then
                local boxData = spyVoApi:getBoxInfoData(tonumber(k))
                if boxData then
                    local status, leftTime = spyVoApi:getInformationStatus(boxData)
                    if status == 1 and leftTime then
                        v:setString(GetTimeStrForFleetSlot(leftTime))
                    else
                        G_addLb(v:getParent(), ccp(G_getW(v:getParent())/2,5), getlocal("daily_scene_get"), G_getLS(18,16), {anchorCcp=ccp(0.5,1), childNum=1})
                        v:removeFromParentAndCleanup(true)
                        self.spyBoxTimeLbTb[k] = nil
                    end
                end
            end
        end
    end

    if G_isNull(self.spyBoxBtnItem) == false then
        if spyVoApi:checkBoxShowRedPoint() == true then
            G_addRedPointSp(self.spyBoxBtnItem,ccp(63,57))
        else
            G_removeRedPointSp(self.spyBoxBtnItem)
        end
    end
end





