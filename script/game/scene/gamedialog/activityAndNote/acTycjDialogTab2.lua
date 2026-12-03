-- 活动 汤圆抽奖 第2页 任务
acTycjDialogTab2={}
function acTycjDialogTab2:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    G_ap("public/aczjdz_new")
	return nc
end

function acTycjDialogTab2:init(layerNum,parent)
	self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.parent=parent
	self:initContent()
	return self.bgLayer
end

function acTycjDialogTab2:initContent()

    self.contentBg = CCLayer:create()
    self.contentBg:setAnchorPoint(ccp(0,0))
    self.contentBg:setPosition(0,0)
    self.bgLayer:addChild(self.contentBg, 1)

    local bkgSp=G_addSp_noPlist(self.contentBg, "public/acTycj/acTycj_taskBg.jpg", ccp(0,G_SH-80), {anchorCcp=ccp(0,1), childNum=0})

    self.cellWidth = G_SW
    self.cellHeight = 170
    self.tvData = acTycjVoApi:getTaskList()
    self.tvNum = SizeOfTable(self.tvData)
    local function tvCallBack(...)
        return self:eventHandler(...)
    end
    local hd=LuaEventHandler:createHandler(tvCallBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.cellWidth,G_SH-80-G_getH(bkgSp)-5),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(0,0)
    self.contentBg:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(50)
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function acTycjDialogTab2:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.tvNum
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(self.cellWidth,self.cellHeight)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local cellIdx = idx + 1
        local cellData = self.tvData[cellIdx]

        local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("bagItemBg2.png",CCRect(285, 100, 10, 5),function()end)
        backSprie:setContentSize(CCSizeMake(self.cellWidth-15, self.cellHeight-6))
        backSprie:setPosition(self.cellWidth/2, self.cellHeight/2)
        cell:addChild(backSprie)
        G_addSp(backSprie, ccp(G_getW(backSprie),0), "bagItemBg3.png", {anchorCcp=ccp(1,0)})

        local bgWidth = backSprie:getContentSize().width
        local bgHeight = backSprie:getContentSize().height

        local titlgBg = G_addSp(backSprie, ccp(3,G_getH(backSprie)-3), "aczjdz_new_titleBg.png", {anchorCcp=ccp(0,1)})
        local curSchedule, totalSchedule = acTycjVoApi:getTaskSchedule(cellData.index)
        local taskNameStr = getlocal("activity_chunjiepansheng_"..cellData.type.."_title",{curSchedule,totalSchedule})
        if cellData.type == "hf" then
            taskNameStr = getlocal("buyGemsTiTle")
        end
        G_addWrapLb(titlgBg, ccp(10, G_getH(titlgBg)/2), taskNameStr, G_getLS(20,16), bgWidth-50, {anchorCcp=ccp(0, 0.5),lbType="left",lbTypeV="center"})

        local rwdList = FormatItem(cellData.r, nil, true)
        local posXTb = G_getIconSequencePosx(1,100,25,#rwdList)
        for k,v in pairs(rwdList) do
            G_addItem(backSprie, self.layerNum, ccp(posXTb[k], 21), 80, v, {anchorCcp=ccp(0,0), touchNum=3, isShowNum=true})
        end

        -- 当前完成次数和最大完成次数
        local cur, total = acTycjVoApi:getTaskCompleteNum(cellData.index)
        local btnItem
        local numLb = nil
        if cellData.type == "hf" then
            local function buyHandler()
                if not G_checkClickEnable() then
                    do return end
                else
                    base.setWaitTime = G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                local curNum, maxNum = acTycjVoApi:getTaskCompleteNum(cellData.index)
                local leftNum = maxNum - curNum
                if leftNum <= 0 then
                    do return end
                end
                local rewardItem = rwdList[1]
                local costGems = cellData.value
                local function sureToBuy(selectNum)
                    local needGem=costGems*selectNum-playerVoApi:getGems()
                    if needGem > 0 then
                        GemsNotEnoughDialog(nil,nil,needGem,self.layerNum+1,costGems*selectNum)
                        do return end
                    else
                        local function requestCallBack()
                            if numLb and G_isNull(numLb) == false then
                                local curNum, maxNum = acTycjVoApi:getTaskCompleteNum(cellData.index)
                                numLb:setString(getlocal("ac_redbagback_lb3",{curNum, maxNum}))
                            end
                            local rewardTb = {}
                            local newItem = G_clone(rewardItem)
                            newItem.num = newItem.num * selectNum
                            table.insert(rewardTb, newItem)
                            G_showRewardTip(rewardTb)
                            playerVoApi:setGems(playerVoApi:getGems()-costGems*selectNum)
                            self:refreshTv()
                        end
                        acTycjVoApi:requestTaskReward(requestCallBack,cellData.index,selectNum)
                    end
                end
                local params = {} -- newSmall的基础参数
                params.layerNum = self.layerNum + 1
                params.titleStr = " "
                params.width = 540
                params.height = 500
                params.jpgBg = true

                params.dataTb = {} -- newSmall的特殊处理参数
                params.dataTb.selectCallBack = sureToBuy
                params.dataTb.item = rewardItem
                params.dataTb.btn = { pic = "newUI_btn5.png", str = getlocal("buy")}
                params.dataTb.selectMax = leftNum
                params.dataTb.selectMin = params.dataTb.selectMax > 0 and 1 or params.dataTb.selectMax
                params.dataTb.costItem = { pic = "IconGold.png", num = costGems}
                G_showSelectNumNewSD(params)
            end
            local btnPic = "newUI_btn4.png"
            local btnStr = getlocal("buy")
            local clickEnabled = true
            if acTycjVoApi:getTaskStatus(cellData.index) == 3 then
                btnStr = getlocal("acTycj_btnStr1")
                clickEnabled = false
                btnPic = "newUI_btn5.png"
            end
            btnItem = G_addBtn(backSprie, self.layerNum, ccp(bgWidth-20, 21), btnStr, btnPic, btnPic, buyHandler, {anchorCcp=ccp(1,0), touchNum=3, childNum=3})
            btnItem:setEnabled(clickEnabled)
        else
            local btnStatus = acTycjVoApi:getTaskStatus(cellData.index) -- 1=前往 2=领取 3=已领取
            local btnStr = getlocal("activity_heartOfIron_goto")
            local btnPic = "newUI_btn5.png"
            local clickEnabled = true
            if btnStatus == 2 then
                btnStr = getlocal("daily_scene_get")
                btnPic = "newUI_btn6.png"
            elseif btnStatus == 3 then
                btnStr = getlocal("activity_hadReward")
                clickEnabled = false
                if cellData.type == "dl2" then
                    btnStr = getlocal("acTycj_btnStr2")
                end
            end
            local function btnHandler()
                if not G_checkClickEnable() then
                    do return end
                else
                    base.setWaitTime = G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                if btnStatus == 1 then
                    G_goToDialog(cellData.type,self.layerNum,true)
                elseif btnStatus == 2 then
                    local function requestCallBack()
                        self:refreshTv()
                    end
                    acTycjVoApi:requestTaskReward(requestCallBack,cellData.index)
                end
            end
            btnItem = G_addBtn(backSprie, self.layerNum, ccp(bgWidth-20, 21), btnStr, btnPic, btnPic, btnHandler, {anchorCcp=ccp(1,0)})
            btnItem:setEnabled(clickEnabled)
        end
        local numStr = getlocal("ac_redbagback_lb3",{cur,total})
        if cellData.type == "hf" then
            numStr = getlocal("ac_redbagback_lb3",{cur,total})
        end
        if total <= 0 then
            numStr = nil
        end
        if numStr then
            numLb=G_addWrapLb(btnItem, ccp(btnItem:getContentSize().width/2, G_getH(btnItem)+5), numStr, G_t5, 120, {anchorCcp=ccp(0.5, 0),lbType="center",lbTypeV="bottom"})
        end

        -- if serverSeaWarTeamVoApi:checkTaskHasReward(taskKey) then
        --     G_addRedPointSp(backSprie,ccp(bgWidth-15,bgHeight-15))
        -- end

        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then
    elseif fn=="ccTouchEnded"  then
    end
end

function acTycjDialogTab2:refreshTv()
    if self.parent:checkCanRefresh() == false then
        do return end
    end
    if self.contentBg and G_isNull(self.contentBg) == true then
        do return end
    end
    if self.tv then
        self.tvData = acTycjVoApi:getTaskList()
        self.tvNum = SizeOfTable(self.tvData)
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

function acTycjDialogTab2:tick()

end


function acTycjDialogTab2:dispose()

	if self.bgLayer and G_isNull(self.bgLayer) == false then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer = nil
	end

	self = nil

    G_rp("public/aczjdz_new")
end
