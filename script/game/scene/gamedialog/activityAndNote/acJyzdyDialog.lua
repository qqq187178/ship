acJyzdyDialog=commonDialog:new()

function acJyzdyDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
    self.taskData = nil;
    self.selectedTabIndex = 1
    self.boxNodeArr = {}
    G_ap("public/acJyzdy/acJyzdy")
    G_ap("public/acJjry/acJjry2")  --任务背景条
    G_ap("public/acJjry/acJjry3")
	return nc
end
  
function acJyzdyDialog:initBg()
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end

    local topForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()end)
    topForbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    topForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    topForbidSp:setAnchorPoint(ccp(0.5, 0))
    topForbidSp:setPosition(G_VisibleSizeWidth/2,G_SH - 273)
    topForbidSp:setVisible(false)
    self.bgLayer:addChild(topForbidSp)

    self.vo= acJyzdyVoApi:getAcVo()
    
    local timeTips=GetTTFLabel(getlocal("activity_timeLabel") .. " :",G_getLS(20,16))
    timeTips:setColor(ccc3(101,227,254))
    timeTips:setAnchorPoint(ccp(0.5,0.5))
    timeTips:setPosition(ccp(G_SW / 2,G_SH - 90))
    self.bgLayer:addChild(timeTips,5)

    local timeStr=activityVoApi:getActivityTimeStr(self.vo.st,self.vo.et)
    local timeLabel=GetTTFLabel(timeStr,G_getLS(20,16))
    timeLabel:setAnchorPoint(ccp(0.5,0.5))
    timeLabel:setPosition(ccp(G_SW / 2,G_getPy(timeTips) - 22))
    self.bgLayer:addChild(timeLabel,5)
    self.timeLabel = timeLabel

    local tb = {childNum = 5,anchorCcp = ccp(1, 0.5)}
    G_addInfoBtn(self.bgLayer, self.layerNum + 1,ccp(G_SW - 18, G_SH-102), 4, "ac_jyzdy_info",tb)
    
    local bimg = "ac_jyzdy_banner.png"
    if self.vo.appear > 1 then
        bimg = "ac_jyzdy_banner_v"..self.vo.appear..".png"
    end

    self.task_banner = G_addSp(self.bgLayer,ccp(G_SW / 2,G_SH-77),bimg,{anchorCcp=ccp(0.5,1)})

    local score_bg = G_addScale9Sp(self.bgLayer,ccp(17,G_SH-174),"ac_jyzdy_num_fl.png", CCRect(5,15, 1, 1),CCSizeMake(139,27))
    local rd = acJyzdyVoApi:getScorePro()
    local scoreItem = G_addItem(score_bg,self.layerNum + 1,ccp(17.5,13),35,rd,{anchorCcp = ccp(0.5,0.5),isNoBg = true,isShowNum = false})
    self.scoreLb = G_addLb(score_bg,ccp(56,14),"",G_getLS(22,18),{anchorCcp = ccp(0,0.5)})
	-- G_addWrapLb(self.bgLayer,ccp(G_SW / 2 + 60,G_SH - 160),getlocal("ac_jyzdy_tips1"),G_getLS(22,18),500, {fColor = ccc3(101,227,254),anchorCcp=ccp(0.5, 0.5),lbType="center"})
    self:updateUI()
    self:initUnLockNode()
end

function acJyzdyDialog:initUnLockNode()
    local unlockLayer = CCLayer:create()
    unlockLayer:setPosition(0,0)
    self.bgLayer:addChild(unlockLayer)
    local uimg = "public/acJyzdy/ac_jyzdy_unlock_bg.jpg"
    if self.vo.appear > 1 then
        uimg = "public/acJyzdy/ac_jyzdy_unlock_bg_v"..self.vo.appear..".png"
    end
    local bkgSp=G_addSp_noPlist(unlockLayer, "public/acJyzdy/ac_jyzdy_unlock_bg.jpg", ccp(11,3), {anchorCcp=ccp(0,0)})
	local mW,mH = G_getW(bkgSp),G_getH(bkgSp)
    self.rdTips = G_addWrapLb(bkgSp,ccp(mW / 2,661),"",G_getLS(22,18),198, {anchorCcp=ccp(0.5, 0.5),lbType="center",lbTypeV = "center"})
    self.rdTips1= G_addWrapLb(bkgSp,ccp(mW / 2,501),"",G_getLS(22,18),340, {fColor = ccc3(101,227,254),anchorCcp=ccp(0.5, 0.5),lbType="center",lbTypeV = "center"})
    G_addWrapLb(bkgSp,ccp(mW / 2,382),getlocal("ac_jyzdy_tips2"),G_getLS(22,18),198, {anchorCcp=ccp(0.5, 0.5),lbType="center",lbTypeV = "center"})
    local rimg = "ac_jyzdy_jlyl.png"
    if self.vo.appear > 1 then
        rimg = "ac_jyzdy_jlyl_v"..self.vo.appear..".png"
    end
    self.rewardBg = G_addSp(bkgSp,ccp(mW / 2,242),rimg,{anchorCcp=ccp(0.5,0.5)})
    self.unlockLayer = unlockLayer
    self.unlockLayer:setVisible(false)
end

function acJyzdyDialog:updateUnLockNode(idx)
    local curDay = acJyzdyVoApi:getCurDay()
    local daysShowList=acJyzdyVoApi:getCfg("daysShowList")
    local dayCfg = daysShowList[idx]
    self.rdTips:setString(getlocal("ac_jyzdy_rd_tips",{dayCfg.dayScore}))
    self.rdTips1:setString(getlocal("ac_jyzdy_task_tips",{idx}))

    --奖励列表
    if self.rewardBg then
        self.rewardBg:removeAllChildrenWithCleanup(true)
    end
    local max = 5
    -- local cfg = {day=1,dayScore=150,r={p={{p1346=10,index=1},{p19=10,index=2},{p19=10,index=3},{p19=10,index=4},{p19=10,index=5}},overload={{e1=10,index=6}}}}
    local rd = FormatItem(dayCfg.r, nil, true)
    -- local rd = FormatItem(cfg.r, nil, true)
    local size = SizeOfTable(rd)
    local bW,bH= G_getW(self.rewardBg),G_getH(self.rewardBg)
    local sc,mw,mid,yc,ymid = 75,70,38,71,20
    local posXTb = G_getIconSequencePosx(2,mw + mid,bW/2,size)
    for k,v in pairs(rd) do
        local x,y
        if size <= max then
            x,y= posXTb[k],bH / 2
        else
            local xnum = k
            local ynum = 1
            if k > max then
                xnum = 1
                ynum = math.floor(k / max) + 1
            end
            x = (xnum-1) * (mw + mid) + sc
            y =  bH - (ynum-1) * (mw + ymid) - yc
        end
        local icon = G_addItem(self.rewardBg,self.layerNum + 1,ccp(x,y),mw,v,{isShowNum = true,anchorCcp = ccp(0.5,0.5)})
        if v.type == "p" then
            G_showPropDetail2(v.key,icon,nil,nil,self.layerNum + 1,88,0)
        end
    end
end

function acJyzdyDialog:updateUI()
    local acScore = acJyzdyVoApi:getScore()
    self.scoreLb:setString(acScore)
end

function acJyzdyDialog:initTableView()
	self:initTabBtn()
    self:initProNode()
    local function callBack(...)
        return self:eventHandler(...)
    end
    
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW,G_SH - 385),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(0,0))
    self.bgLayer:addChild(self.tv)
end

function acJyzdyDialog:initTabBtn()
	self.allTabs={}
    local sc,wh,mid =80,92,30
    local daysShowList = acJyzdyVoApi:getCfg("daysShowList")
    local tabFunc = function(k1,k2,tag)
        self:tabClick(tag)
    end
    for k,v in pairs(daysShowList) do
        local x = (k - 1) * (wh + mid) + sc
        local state = acJyzdyVoApi:getCurDayState(k)
        local str = state == 1 and "ac_jyzdy_day_1.png" or "ac_jyzdy_day_2.png"
        if self.vo.appear > 1 then
            str = state == 1 and "ac_jyzdy_day_1_v"..self.vo.appear..".png" or "ac_jyzdy_day_2_v"..self.vo.appear..".png"
        end
        local sp = G_addSp(self.bgLayer,ccp(x, G_SH - 332),str,{tag = k,callFun = tabFunc,layerNum = self.layerNum + 1,anchorCcp=ccp(0.5,0.5)})
        local lb = G_addWrapLb(sp, ccp(G_getW(sp)/2,G_getH(sp)/2), getlocal("activity_sevendays_dayCount",{k}), G_getLS(22,16), wh,{anchorCcp=ccp(0.5,0.5),lbType="center"})
        local redPoint = G_addSp(sp,ccp(G_getW(sp)/2 - 5,G_getH(sp) - 17), "newNumBg.png", {anchorCcp=ccp(0, 0),childNum=10})
        self.allTabs[k] = {sp = sp,lb = lb,tag = k,redPoint = redPoint}
    end

    local tindex = self.selectedTabIndex or 1
    self.taskData = acJyzdyVoApi:getTaskData(tindex)
    self:tabClick(tindex)
    self:refreshRed()
end

function acJyzdyDialog:refreshRed()
    for k,v in pairs(self.allTabs) do
        local able = acJyzdyVoApi:getTaskRedByKey(k)
        v.redPoint:setVisible(able)
    end
end

function acJyzdyDialog:tabClick(idx, isEffect)
    if isEffect==false then
    else
        PlayEffect(audioCfg.mouseClick)
    end
    self.selectedTabIndex=idx
	for k,v in pairs(self.allTabs) do
        local str = idx == k and "ac_jyzdy_day_3.png" or "ac_jyzdy_day_2.png"
        if self.vo.appear > 1 then
            str = idx == k and "ac_jyzdy_day_3_v"..self.vo.appear..".png" or "ac_jyzdy_day_2_v"..self.vo.appear..".png"
        end
        local state = acJyzdyVoApi:getCurDayState(k)
        if state == 1 then
            str = "ac_jyzdy_day_1.png"
            if self.vo.appear > 1 then
                str = "ac_jyzdy_day_1_v"..self.vo.appear..".png"
            end
        end
        G_changeSprite(v.sp,str)
    end
    local state = acJyzdyVoApi:getCurDayState(idx)
    if state == 1 then
        if self.tv and tolua.cast(self.tv, "LuaCCTableView") then
             self.tv:setPositionX(99999)
            self.tv:setVisible(false)
        end
        self.unlockLayer:setVisible(true)
        self:updateUnLockNode(idx)
    else
        self.unlockLayer:setVisible(false)
        self.taskData = acJyzdyVoApi:getTaskData(idx)
        if self.tv and tolua.cast(self.tv, "LuaCCTableView") then
            self.tv:setVisible(true)
            self.tv:reloadData()
            self.tv:setPositionX(0)
        end
    end

   
end

function acJyzdyDialog:eventHandler(handler,fn,idx,cel)
    local rankList = self.taskData
    local height = 153
    if fn=="numberOfCellsInTableView" then
        if(next(rankList)==nil)then
            return 0
        end
        return #rankList
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(G_SW, height)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local cellNode = {}
        local cellIdx = idx+1
        local cellData = rankList[cellIdx]
        local bH = 149
        if cellData then
            local backSprie =G_addSp(cell, ccp(9,0), "ac_jjry_task_bkg.png", {anchorCcp=ccp(0,0)})
    
            local taskName = G_addWrapLb(backSprie,ccp(10,bH - 20),"",G_getLS(20,16),G_SW - 20)

            local taskNum = G_addWrapLb(backSprie,ccp(G_SW - 30,bH - 30),"",G_getLS(20,16),G_SW -20,{anchorCcp=ccp(1,0.5),lbType = "right"})
          
            local function goBtnCallback1(idx,y)
                    self:goBtnBack(idx)
            end
            local goBtn,btnLable=GetButtonItem("newUI_btn5.png","newUI_btn5.png","newUI_btn5.png",goBtnCallback1,idx + 1,"",22,7)
            goBtn:setAnchorPoint(ccp(0.5,0.5))
            goBtn:setSelectedImage(nil)
            local bigRewardMenu=CCMenu:createWithItem(goBtn)
            bigRewardMenu:setTouchPriority(-(self.layerNum-1)*20-2)
            bigRewardMenu:setPosition(ccp(G_SW - goBtn:getContentSize().width / 2 - 30,bH / 2 - 10))
            backSprie:addChild(bigRewardMenu)
    
            local rd = FormatItem(cellData.r, nil, true)
            local itemW1 = 70
            local midW1 = 10
            local sx = 58
            for k,v in pairs(rd) do
                local icon,iconScale
                icon,iconScale = G_getItemIcon(v,itemW1,true,self.layerNum + 2,nil)
                icon:setTouchPriority(-(self.layerNum-1)*20-3)
                icon:setAnchorPoint(ccp(0.5,0))
                icon:setPosition(ccp(sx+(k-1)*(itemW1+midW1),20))
                backSprie:addChild(icon)
                local numLb=GetTTFLabel("x"..FormatNumber(v.num),22/iconScale)
                numLb:setAnchorPoint(ccp(1,0))
                numLb:setTag(88)
                numLb:setPosition(icon:getContentSize().width-5,5)
                icon:addChild(numLb)
        
                if v.type == "p" then
                    G_showPropDetail2(v.key,icon,nil,nil,self.layerNum,88,0)
                end
            end
            cellNode = {goBtn = goBtn,taskNum = taskNum,btnLable = btnLable,taskName = taskName}
        end
        self:updateCell(cellNode,idx + 1)
        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then

    elseif fn=="ccTouchEnded"  then
       
    end
end

function acJyzdyDialog:updateCell(cell,idx)
    local cellData
    local cellCfg = self.taskData[idx]
    if self.vo.task[self.selectedTabIndex] and self.vo.task[self.selectedTabIndex]["i" ..cellCfg.index] then
        cellData = self.vo.task[self.selectedTabIndex]["i" ..cellCfg.index]
    else
        cellData = {[1] = 0,[2] = cellCfg.value}
    end
    local curV = cellData[1]
    if curV > cellCfg.value then
        curV = cellCfg.value
    end
    local params = {[1] = cellData[1], [2] = cellCfg.value}
    if cellCfg.task=="sz" then
        local shipTb = {1,2,0,3,0,0,0,4}
        params = {cellCfg.value, getlocal("alienArms_shipColor"..cellCfg.quality), cellCfg.shipType == 0 and getlocal("ac_rcxl1_taskLb1") or getlocal("help4_t1_t"..shipTb[cellCfg.shipType]), cellData[1]}
    end
    local taskStr = G_getTaskName(cellCfg.task,params)
    cell.taskName:setString(taskStr)
    local state = acJyzdyVoApi:getTaskState(self.selectedTabIndex,cellCfg.index)
    if state == 1 then  
        cell.goBtn:setEnabled(true)
        G_changeBtnNormalImage(cell.goBtn,"newUI_btn5.png")
        cell.btnLable:setString(getlocal("ac_zjzb_lb8"))
    elseif state == 2 then 
        cell.goBtn:setEnabled(true)
        G_changeBtnNormalImage(cell.goBtn,"newUI_btn6.png")
        cell.btnLable:setString(getlocal("superEquipLimit_tab1_drawBtn"))
    elseif state == 3 then 
        cell.goBtn:setEnabled(false)
        G_changeBtnNormalImage(cell.goBtn,"newUI_btn5.png")
        cell.btnLable:setString(getlocal("activity_jinjiezhuangbei_2"))
    end
end 

function acJyzdyDialog:goBtnBack(idx)
    local cellCfg = self.taskData[idx]
    local state = acJyzdyVoApi:getTaskState(self.selectedTabIndex,cellCfg.index)
    if state == 3 then
        return 
    end
    if state == 1 then  
        G_goToDialog(cellCfg.task, self.layerNum,true)
    elseif state == 2 then 
        local function taskRewardCallBack(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.jyzdy then
                acJyzdyVoApi:updateData(sData.data.jyzdy)
                if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"})== true then
                    FormatItem2(sData.data.jyzdy.reward, true, true)
                    self:updateUI()
                    self:updateProNode()
                    local cellCfg = self.taskData[idx]
                    G_dadian2("ac_jyzdy_task_".. self.selectedTabIndex .. "_" .. cellCfg.index,1)
                    self.taskData = acJyzdyVoApi:getTaskData(self.selectedTabIndex)
                    self.tv:reloadData()
                    self:refreshRed()
                end
            end
        end
        socketHelper:jyzdy_task(self.selectedTabIndex,cellCfg.index,taskRewardCallBack)
    end
end

function acJyzdyDialog:initProNode()
    -- 积分
    local scoreRList=acJyzdyVoApi:getCfg("scoreRList")
	local proSpr = AddProgramTimer(self.bgLayer,ccp(G_SW / 2,G_SH - 227),11,12,"","ac_jyzdy_pro_fl.png","ac_jyzdy_pro.png",13,1,1)
	local timerSpriteLv=self.bgLayer:getChildByTag(11)
	timerSpriteLv=tolua.cast(timerSpriteLv,"CCProgressTimer")
	timerSpriteLv:setPercentage(0)
    self.timerSpriteLv=timerSpriteLv
	local timerSpriteBg=self.bgLayer:getChildByTag(13)
	timerSpriteBg=tolua.cast(timerSpriteBg,"CCSprite")
    local size = SizeOfTable(scoreRList)
    local pW,pH = G_getW(proSpr),G_getH(proSpr)
    --宝箱列表
    for key, value in pairs(scoreRList) do
        --宝箱
       local function jumpFunc(idx)
           if G_checkClickEnable()==false then
               do return end
           else
               base.setWaitTime=G_getCurDeviceMillTime()
           end
       end
       local rd = FormatItem(value.r,nil,true)[1]
       local x = pW * (key / size) - 30
      
       local btn_tjlb,btn_tjlbMenu = G_addBtn(proSpr, self.layerNum+1, ccp(x,pH / 2), "", "ac_jyzdy_bx_1.png", "ac_jyzdy_bx_1.png", jumpFunc, {tag = value.index,anchorCcp=ccp(0.5, 0.5),childNum = 10})
       btn_tjlb:setDisabledImage(nil)
       btn_tjlb:setSelectedImage(nil)

       --宝箱特效
       local boxEff=G_addOneEff(btn_tjlb, ccp(25,26), 10, "ac_jyzdy_eff"..value.rType .. "_", {blendInfo={GL_SRC_ALPHA,GL_ONE},anchorCcp=ccp(0.5,0.5),childNum=5})
       local rLb = G_addLb(proSpr,ccp(x,-32),value.score,G_getLS(18,16),{anchorCcp = ccp(0.5,0.5)})

       local function boxTouch(tag, obj)
        local state = acJyzdyVoApi:getBoxState(key)
           if value.rType == 2 and state == 2 then --可选奖励
                acJyzdyVoApi:showSelectRSD(self.layerNum + 5, value.index,function(index) 
                    self:clickBox(tag,index)
                end)
                return false
           end
           local ln = 4
           local size = SizeOfTable(FormatItem(value.r,nil,true)) 
           local th = math.ceil(size / ln) * 130  + 180
           local topDesc = value.rType == 2 and getlocal("ac_jyzdy_tips3") or getlocal("ac_jyzdy_tips4")
           local ptb = {
               showProNum = true,
               okBtnStr = getlocal("confirm"),
               okFunc = function ()
						
               end,
           }
           if state == 2 then
                ptb.okBtnStr = getlocal("superEquipLimit_tab1_drawBtn")
                ptb.okFunc = function ()
                    self:clickBox(tag)
                end
            end
           G_showReward5(self.layerNum+1, CCSizeMake(540, th), topDesc,value.r,getlocal("ac_jjhd_award"), ln ,ptb)
           return false
       end

       local rItem,temp= G_addItem(proSpr,self.layerNum+1,ccp(x,pH / 2),80,rd,{callFun = boxTouch,touchNum = 4,isNoBg = true,childNum = 10,anchorCcp = ccp(0.5,0.5),tag = value.index})
       rItem:setOpacity(0)
       self.boxNodeArr[value.index] = {rType = value.rType,boxEff = boxEff,rItem = rItem,btn_Box =btn_tjlb,score = value.score}
   end
   self:updateProNode()
end

function acJyzdyDialog:updateProNode()
    local max = 0 
    local acScore = acJyzdyVoApi:getScore()
    local scoreRList=acJyzdyVoApi:getCfg("scoreRList")
    local size = SizeOfTable(scoreRList)

    for key, value in pairs(self.boxNodeArr) do
        local state = acJyzdyVoApi:getBoxState(key)
        G_changeBtnNormalImage(value.btn_Box,"ac_jyzdy_bx" .. value.rType .."_" .. state .. ".png")
        value.boxEff:setVisible(state == 2)
        if acScore >= value.score then
            if max < key then
                max = key
            end
        end
    end
    self.timerSpriteLv:setPercentage(max / size * 100)
end

function acJyzdyDialog:clickBox(idx,check)
    local function callback(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.jyzdy then
            if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"})== true then
                acJyzdyVoApi:updateData(sData.data.jyzdy)
                FormatItem2(sData.data.jyzdy.reward, true, true)
                self:updateProNode()
                G_dadian2("ac_jyzdy_boxReward_" .. idx)
            end
        end
    end
    local index = nil
    if check then
        index = check
    end
    socketHelper:jyzdy_reward(idx,index,callback)
end

function acJyzdyDialog:tick()
   
end

function acJyzdyDialog:dispose()
    G_rp("public/acJyzdy/acJyzdy")
    G_rp("public/acJjry/acJjry2")
    G_rp("public/acJjry/acJjry3")
    G_rj("public/acJyzdy/ac_jyzdy_unlock_bg.jpg")
    if self.vo.appear > 1 then
        local uimg = "public/acJyzdy/ac_jyzdy_unlock_bg_v"..self.vo.appear..".png"
        G_rj(uimg)
    end
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end




