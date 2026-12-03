lhljBoxTaskSD=newSmallDialog:new()

function lhljBoxTaskSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
    nc.bkg = "BlackBg.png"
    nc.bkgRect = CCRectMake(2,2,2,2)
    self.selectglIndex = 1
    nc.dialogWidth = G_SW
    nc.dialogHeight = G_SH
    self.rateLbArr = {}
    G_ap("public/yellowFlicker", 1)
    G_ap("public/acLhlj/acLhlj_plane")
    G_ap("public/acLhlj/acLhlj_ac_gift")
	return nc
end

function lhljBoxTaskSD:initOtherParams(params)
    self.isWin = params.isWin or 2
end

function lhljBoxTaskSD:initContent()
    acLhljBoxVoApi:addShowedDialog(self)
    self.bgLayer:setOpacity(0)
    self.closeBtnItem:setVisible(false)
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end
    if self.titleBg then
        self.titleBg:setVisible(false)
    end

    local mask = G_addScale9Sp2(self.bgLayer, ccp(0,0), "ac_lhlj_black_sc9.png", CCRect(5,5, 1, 1), CCSizeMake(G_SW,G_SH), {opacity = 0,layerNum = self.layerNum, anchorCcp = ccp(0,0)})

    local mw,mh = 553,718

    local bg = G_addSp_noPlist(self.bgLayer, "public/acLhlj/ac_lhlj_task_bg.png", ccp(G_SW /2,G_SH - 221), {anchorCcp=ccp(0.5,1)})
    self.bg = bg

    local tlb = G_addWrapLb(self.bg,ccp(mw / 2,mh - 17),getlocal("task"),G_getLS(22,20),mw, {fColor = ccc3(37,57,64),anchorCcp=ccp(0.5,0.5), lbType="center"})
    
    local closeFunc = function()
        self:close()
    end

    G_addSp(bg,ccp(mw - 14,G_getH(bg) - 6),"ac_lhlj_close1.png",{callFun = closeFunc,layerNum = self.layerNum ,anchorCcp=ccp(1,1)})

    self.vo = acLhljBoxVoApi:getVo()

    self.cfg = acLhljBoxVoApi:getCfg()

    self:refreshTaskList()

    local function callBack(...)
        return self:eventHandler2(...)
    end
    local hd1= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(532,486),nil)
    self.tv:setPosition(ccp(11,22))
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.bg:addChild(self.tv,1)

    self:initBanner()
end

function lhljBoxTaskSD:refreshTaskList()
    local activeCfg = acLhljBoxVoApi:getActivityCfg()
    self.taskList = {}
    local tempList,temp1,temp2 = {},{},{}
    tempList = activeCfg.dailyrw
    for k, v in pairs(tempList) do
        v.index = k
        local state,pro = acLhljBoxVoApi:checkTaskState(1,v.type)
        if state == 1 then
            table.insert(self.taskList,v)
        elseif state == 0 then
            table.insert(temp1,v)
        elseif state == 2 then
            table.insert(temp2,v)
        end
    end
    for k, v in pairs(temp1) do
        table.insert(self.taskList,v)
    end
    for k, v in pairs(temp2) do
        table.insert(self.taskList,v)
    end
end


function lhljBoxTaskSD:initBanner()
    if self ~= nil and self.thisNode ~= nil then
		self.thisNode:removeFromParentAndCleanup(true)
		self.thisNode = nil
	end

	self.thisNode = CCNode:create()
    self.thisNode:setContentSize(CCSizeMake(G_getW(self.bg),G_getH(self.bg)))
	self.thisNode:setPosition(self.bg:getPosition())
    self.thisNode:setAnchorPoint(self.bg:getAnchorPoint())
	self.bgLayer:addChild(self.thisNode,3)

    local acvo = acLhljBoxVoApi:getVo()
    local num = acLhljBoxVoApi:getCurDay()
    local score = acvo and acvo.active.task["c1"] or 0

    local activeCfg = acLhljBoxVoApi:getActivityCfg() 
    local banner = G_addSp(self.thisNode,ccp(G_getW(self.thisNode) / 2,G_getH(self.thisNode) - 38),"ac_lhlj_task_banner.png",{anchorCcp=ccp(0.5,1)})
    local scoreBg = G_addSp(banner, ccp(5,G_getH(banner) - 38), "ac_lhlj_task_hydf.png", {anchorCcp = ccp(0,1), scale = 1})
    G_addWrapLb(scoreBg, ccp(G_getW(scoreBg)/2, G_getH(scoreBg) - 44),score, G_getLS(28, 28), G_getW(scoreBg), {fColor = ccc3(255,255,229),anchorCcp = ccp(0.5,0.5), hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentTop})
    --添加数字图片  getlocal("crazytank_task_lb2")
    G_addWrapLb(scoreBg, ccp(G_getW(scoreBg)/2 - 2, 43),getlocal("crazytank_task_lb2"), G_getLS(18, 18), G_getW(scoreBg), {fColor = ccc3(255,255,255),anchorCcp = ccp(0.5,0.5), hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentTop})

    local proValue = acLhljBoxVoApi:getTaskPro(1)
    AddProgramTimer(banner, ccp(305, 57), 11, 22, "", "ac_lhlj_plane_proBkg.png", "ac_lhlj_plane_pro.png", 33, 430/474)
    taskPro = tolua.cast(banner:getChildByTag(11), "CCProgressTimer")
    taskPro:setPercentage(proValue*100)

    local rewardCfg =  activeCfg.dailyre 
    local itemPosXTb = {110,195,279,364,448}
    for k, v in pairs(rewardCfg) do
        local nf = G_addSp(banner, ccp(itemPosXTb[k] + 30,17), "ac_lhlj_gift_cell_lv_bkg.png", {anchorCcp = ccp(0.5,0), scale = 1})
        G_addLb(nf,ccp(G_getW(nf)/2,G_getH(nf)/2 + 2), v.mb, 16, {anchorCcp = ccp(0.5,0.5), fColor = ccc3(37, 57, 64)})
        
        local item = G_addItem(banner, self.layerNum, ccp(itemPosXTb[k] + 30,80), 60,FormatItem(v.free)[1], {islhlj = true,anchorCcp = ccp(0.5,0),touchNum=9,fontSize=18})
        local function getReward()
            acLhljBoxVoApi:sockRequest("war.plan", {t=1,s=k}, function (data)
                self:initBanner()
                if data and data.reward then
                    FormatItem2(data.reward,true,true)
                end
            end)
        end
        if acLhljBoxVoApi:checkTaskProReState(1,k) == 1 then
            G_addScale9Sp2(banner, ccp(itemPosXTb[k] + 30,80), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(100,100), {anchorCcp = ccp(0.5,0), opacity = 0,clickWait=true, priority = -(self.layerNum-1)*20-10, callFun = getReward})
            G_addRectFlicker2(item, 1.3, 1.3, 1, "y", nil, 10)
        elseif acLhljBoxVoApi:checkTaskProReState(1,k) == 2 then
            G_addScale9Sp2(item, getCenterPoint(item), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(100, 100), {childNum = 10,anchorCcp = ccp(0.5,0.5), opacity = 125, priority = -(self.layerNum-1)*20-1, callFun = function ()end})
            G_addSp(item, getCenterPoint(item), "ac_lhlj_task_dh.png", {anchorCcp = ccp(0.5,0.5),scale = 1 / 0.6,childNum = 2,childNum = 11})
        end
    end
end

function lhljBoxTaskSD:eventHandler2(handler,fn,idx,cel)
    local cellH = 100
    if fn=="numberOfCellsInTableView" then
        return SizeOfTable(self.taskList) 
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
        tmpSize = CCSizeMake(532,cellH)
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local k = idx + 1
        local cellData = self.taskList[k]
        if cellData then
            local cellBg = G_addSp(cell,ccp(0,cellH),"ac_lhlj_task_cell_bg.png",{tag = k,anchorCcp = ccp(0,1)})
            local taskCfg = self.taskList[idx+1]
            local state,pro,okPro = acLhljBoxVoApi:checkTaskState(1,taskCfg.type)
            local fixPosY = -20
            G_addLb(cellBg, ccp(55,72+fixPosY), getlocal("crazytank_task_lb1"), G_getLS(20, 16), {anchorCcp = ccp(0.5,0), fColor = ccc3(255,251,149)})
            G_addLb(cellBg, ccp(55,68+fixPosY), "+"..taskCfg.point, G_getLS(18, 16), {anchorCcp = ccp(0.5,1), fColor = ccc3(255,251,149)})
            -- local taskName=G_getTaskName(taskCfg.type,{taskCfg.value1},nil,nil,"_noPro")
            local taskName=getlocal("ac_lhlj_task_" .. taskCfg.type,{[1] = pro,[2] = taskCfg.value1})
            local oknum,limitLb
            if taskCfg.limit then
                -- local maxLimit = math.floor(taskCfg.limit / taskCfg.value1)
                oknum =getlocal("ac_lhlj_task_tips",{[1] = okPro,[2] = taskCfg.limit})
                limitLb = G_addLb(cellBg, ccp(G_getW(cellBg)-75, 67+fixPosY + 12), oknum, G_getLS(20, 16), {anchorCcp = ccp(0.5,0), fColor = ccc3(51,51,51)})
            end

            G_addLb(cellBg, ccp(130,75+fixPosY), taskName, G_getLS(20, 16), {anchorCcp = ccp(0,0), fColor = ccc3(51,51,51)})

            AddProgramTimer(cellBg, ccp(250, 56+fixPosY), 11, 22, pro.."/"..taskCfg.value1, "ac_lhlj_plane_proBkg.png", "ac_lhlj_plane_pro.png", 33, 250/472,nil,nil,nil,24*0.9)
            taskPro = tolua.cast(cellBg:getChildByTag(11), "CCProgressTimer")
            taskPro:setPercentage(pro/taskCfg.value1*100)
            tolua.cast(taskPro:getChildByTag(22), "CCLabelTTF"):setScaleX(1/(250/472))
            tolua.cast(taskPro:getChildByTag(22), "CCLabelTTF"):setColor(ccc3(51,51,51))
            local function gotoFun()
                acLhljBoxVoApi:taskGoto(taskCfg.type, self.layerNum + 1)
            end
            local function getReward()
                acLhljBoxVoApi:sockRequest("war.rwdraw", {t=1,s=taskCfg.index}, function (data)
                    if data and data.reward then
                        FormatItem2(data.reward,false,true)
                    end
                    self:refreshList()
                end)
            end
            local btnPic1,btnPic2 = "ac_lhlj_task_btn_qw.png","ac_lhlj_task_btn_qw.png"
            local btnFunc = gotoFun
            local btnEnabled = true
            local btnStr = getlocal("activity_heartOfIron_goto")
            if state == 1 then
                btnPic1,btnPic2 = "ac_lhlj_gift_btn_green.png", "ac_lhlj_gift_btn_green.png"
                btnFunc = getReward
                btnStr = getlocal("daily_scene_get")
            elseif state == 2 then
                btnEnabled = false
                btnStr = getlocal("activity_hadReward")
            end

            -- if state ~= 0 then
                local btn,btnMu,label = G_addBtn(cellBg, self.layerNum, ccp(G_getW(cellBg)-75, G_getH(cellBg)/2), btnStr, btnPic1, btnPic2, btnFunc, {anchorCcp=ccp(0.5, 0.5), childNum=1, clickWait=true, touchNum=4,scale=1,fsize= G_getLS(20, 16) / 1,enabled=btnEnabled})
                label:setColor(ccc3(51,51,51))
                -- else
                -- G_addScale9Sp2(cellBg, ccp(G_getW(cellBg)-75, G_getH(cellBg)/2), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(130,45), {anchorCcp = ccp(0.5,0.5),clickWait=true, clickSound=clickSound, opacity = 0, priority = -(self.layerNum-1)*20-4, callFun = gotoFun})
                
                -- local gotoLb = G_addLb(cellBg, ccp(G_getW(cellBg)-75, G_getH(cellBg)/2), getlocal("activity_heartOfIron_goto"), G_getLS(20, 16), {anchorCcp = ccp(0.5,0.5), fColor = G_ColorGreen})
                if taskCfg.limit then
                    btnMu:setPositionY(G_getH(cellBg)/2 - 14)
                    -- limitLb:setPositionY(67+fixPosY  - 3)
                end
                -- local underline = G_addSp(gotoLb, ccp(G_getW(gotoLb) * 0.5, 0), "croodsline.png", {anchorCcp = Anchor.MiddleCenter, color = G_ColorGreen})
                -- underline:setScaleX(G_getW(gotoLb) / G_getW(underline))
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

function lhljBoxTaskSD:refreshList()
    self:initBanner()
    self:refreshTaskList()
    if self.tv then
        self.tv:reloadData()
    end
end

function lhljBoxTaskSD:dispose()
    acLhljBoxVoApi:removeShowedDialog(self)
    G_rp("public/acLhlj/acLhlj_ac_gift")
    G_rp("public/acLhlj/acLhlj_plane")
    G_rp("public/yellowFlicker", 1)
    G_rj("public/acLhlj/ac_lhlj_task_bg.png")
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end




