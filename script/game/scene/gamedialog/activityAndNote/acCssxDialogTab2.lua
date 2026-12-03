-- 活动擦拭神像 第2页 任务
acCssxDialogTab2={}

function acCssxDialogTab2:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function acCssxDialogTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.parent=parent

	self:initContent()

	return self.bgLayer
end

function acCssxDialogTab2:initContent()
	
    G_addSp_noPlist(self.bgLayer, "public/acCssx/acCssx_banner_v1.png", ccp(0,G_SH-80), {noTouch=true,anchorCcp=ccp(0,1), childNum=0})

    local paramTb = {}
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-20, G_SH-195), 5, "ac_cssx_info", {touchNum=6,anchorCcp=ccp(1,0.5), paramTb=paramTb, childNum=5})

    local st, et = acCssxVoApi:getActiveDate()
    local str = getlocal("activity_timeLabel") .. '\n' .. activityVoApi:getActivityTimeStr(st, et)
    G_addWrapLb(self.bgLayer, ccp(G_SW/2,G_SH-160-10), str, G_getLS(22,18), 450, {anchorCcp=ccp(0.5,1), childNum=5, lbType="center", lbTypeV="top"})

    self.cellWidth = G_SW
    self.cellHeight = 165
    self.dataList = acCssxVoApi:getTaskList()
    self.tvNum = SizeOfTable(self.dataList)
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.cellWidth, G_SH-235-10),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(0,10)
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(50)
end

function acCssxDialogTab2:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.tvNum
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(self.cellWidth, self.cellHeight)
    elseif fn=="tableCellAtIndex" then
    
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local cellIdx = idx + 1
        local cellData = self.dataList[cellIdx]
        if cellData ~= nil then

            local bgSp = G_addScale9Sp(cell, ccp(self.cellWidth/2, self.cellHeight/2), "newUI_bkg1.png", CCRect(19, 19, 2, 2), CCSizeMake(self.cellWidth-20, self.cellHeight-5), {anchorCcp=ccp(0.5,0.5), childNum=0})
            -- 标题
            local titleBg = G_addSp(bgSp, ccp(2, G_getH(bgSp)-4), "newUI_taskTitleBg.png", {anchorCcp=ccp(0,1), childNum=0})

            local taskVo = acCssxVoApi:getTaskVo(cellData.index)
            local completeNum = taskVo ~= nil and (taskVo[1] or 0) or 0
            if taskVo and taskVo[2] and taskVo[2] > 0 then
                completeNum = completeNum - (taskVo[2] * cellData.para)
            end
            local taskDescLb = G_addWrapLb(titleBg, ccp(15,G_getH(titleBg)/2), getlocal("ac_cssx_taskDesc_"..cellData.type,{completeNum, cellData.para}), G_getLS(20,16), G_getW(bgSp)-100, {anchorCcp=ccp(0,0.5), childNum=1, lbType="left", lbTypeV="center"})

            local function checkTvScroll()
                if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                    return true
                else
                    return false
                end
            end
            local posXTb = G_getIconSequencePosx(1,90,15,4)
            local posY = 60
            local rwdTb = FormatItem(cellData.reward,nil,true)
            for k, v in pairs(rwdTb) do
                local itemIconSp,itemIconScale = G_addItem(bgSp, self.layerNum, ccp(posXTb[k],posY), 80, v, {callFun=checkTvScroll,anchorCcp=ccp(0,0.5),touchNum=3,isShowNum=true})
            end            

            local function clickBtnHandler(tag)
                if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                    if G_checkClickEnable()==false then
                        do return end
                    else
                        base.setWaitTime=G_getCurDeviceMillTime()
                    end
                    PlayEffect(audioCfg.mouseClick)
                    if acCssxVoApi:getTaskStatus(cellData.index) == 1 then
                        local function rCallBack()
                            self:refreshTv()
                        end
                        acCssxVoApi:requestTaskReward(rCallBack,cellData.index)
                    elseif acCssxVoApi:getTaskStatus(cellData.index) == 0 then
                        if cellData.type == "lc" then
                            G_closeAllCommonDialog()
                            G_goToDialog(cellData.type, 3, false)
                        else
                            if self.parent and self.parent.tabClick then
                                self.parent:tabClick(0)
                            end
                        end
                    end
                end
            end

            local taskStatus = acCssxVoApi:getTaskStatus(cellData.index)
            local btnPic, btnStr = "newUI_btn5.png", getlocal("activity_heartOfIron_goto")
            if taskStatus == 1 then -- 可领取且未领取
                btnPic = "newUI_btn6.png"
                btnStr = getlocal("daily_scene_get")
            elseif taskStatus == 2 then
                btnStr = getlocal("activity_jinjiezhuangbei_2")
            end
                
            local btnItem = G_addBtn(bgSp, self.layerNum, ccp(G_getW(bgSp)-10, 60), btnStr, btnPic, btnPic, clickBtnHandler, {useBtn6=true, anchorCcp=ccp(1,0.5), touchNum=3})

            if taskStatus == 2 then
                btnItem:setEnabled(false)
            end
        end

        return cell
   elseif fn=="ccTouchBegan" then
       return true
   elseif fn=="ccTouchMoved" then
   elseif fn=="ccTouchEnded"  then
   end
end

function acCssxDialogTab2:refreshTv()
    if G_isNull(self.bgLayer) == false and self.tv then
        self.dataList = acCssxVoApi:getTaskList()
        self.tvNum = SizeOfTable(self.dataList)
        local recordPoint = self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

function acCssxDialogTab2:dispose()
    self.tv = nil
	if self.bgLayer then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer = nil
	end
	
	self = nil

    G_rj("public/acCssx/acCssx_banner_v1.png")
end
