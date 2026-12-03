-- 回收特遣队 奖励升级展示的弹板
acHstqdRewardUpSD=newSmallDialog:new()

function acHstqdRewardUpSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function acHstqdRewardUpSD:initContent()
    G_addSp(self.bgLayer, ccp(self.dialogWidth*0.5, self.dialogHeight - 50), "newUI_bkg10.png", {anchorCcp=ccp(0.5,1)})

    -- 确定按钮
    local btnY = 20
    local function btnFunc()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

		self:close()
    end
    local confirmBtn = G_addBtn(self.bgLayer, self.layerNum, ccp(self.dialogWidth/2, btnY), getlocal("confirm"), "newUI_btn5.png", "newUI_btn5.png", btnFunc, {anchorCcp=ccp(0.5, 0), touchNum=8})

    -- 按钮上的一行描述
    -- local btnDescLb = G_addWrapLb(self.bgLayer, ccp(self.dialogWidth/2, btnY+G_getH(confirmBtn)+10), getlocal("ac_hstqd_lbRewardUpDesc"), G_getLS(20,18), self.dialogWidth-20, {anchorCcp=ccp(0.5, 0),lbType="center", childNum=1, fColor=G_ColorWhite})

    -- 奖励展示部分
    self.cellHight = 140
    self.showTb = acHstqdVoApi:getAcCfg("optionalCellList2")
    local tvY = btnY+G_getH(confirmBtn)+10
    local tvH = self.dialogHeight - 55 - tvY
    local function callBack(...)
        return self:eventHandler1(...)
    end
    local hd1= LuaEventHandler:createHandler(callBack)
    self.tv1=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(self.dialogWidth, tvH),nil)
    self.tv1:setPosition(ccp(0, tvY))
    self.tv1:setMaxDisToBottomOrTop(80)
    self.tv1:setTableViewTouchPriority(-(self.layerNum-1)*20-6)
    self.bgLayer:addChild(self.tv1,1)
    
    -- 防止点穿
    local touchBlockTop=G_addScale9Sp(self.bgLayer, ccp(0, tvY+tvH), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp=ccp(0,0), childNum=1, layerNum=self.layerNum, opacity=0, touchNum=7})
    local touchBlockBottom=G_addScale9Sp(self.bgLayer, ccp(0, tvY), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp=ccp(0,1), childNum=1, layerNum=self.layerNum, opacity=0, touchNum=7})
end

function acHstqdRewardUpSD:eventHandler1(handler,fn,idx,cel)
    local strSize2 = G_getLS(20,16)
    if fn=="numberOfCellsInTableView" then
        return math.ceil(SizeOfTable(self.showTb)/5)
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
        tmpSize = CCSizeMake(self.dialogWidth,self.cellHight)
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local cellBg = G_addScale9Sp(cell, ccp(self.dialogWidth/2, self.cellHight), "newUI_bkg9.png", CCRect(14,14,1,1), CCSizeMake(self.dialogWidth-10, self.cellHight-5), {anchorCcp=ccp(0.5, 1), childNum=1})
        local bgBeginX = (G_getW(cellBg) - 5*76 - 4*20)/2
        for i = 1, 5, 1 do
            local rIndex = idx*5+i
            local rAddCfg = self.showTb[rIndex]
            if rAddCfg then
                local posIndex = rAddCfg[1]
                local addPropNum = rAddCfg[2]
                -- 数字
                local numScale = 1
                local numBg = G_addSp(cellBg, ccp(bgBeginX+(i-1)*96, G_getH(cellBg)-10), "ac_hstqd_numBg.png", {anchorCcp=ccp(0, 1), childNum=1})
                local len = string.len(posIndex)
                local numW = 0
                for j = 1, len, 1 do
                    if string.sub(posIndex, j, j) == "1" then
                        numW = numW + 17
                    else
                        numW = numW + 24
                    end
                end

                local sx = G_getW(numBg) - (G_getW(numBg) - numW)/2
                local numSpY = G_getH(numBg)/2

                for i=len,1,-1 do
                    local picStr="ac_hstqd_numAdd"..string.sub(posIndex, i, i)..".png"
                    local numSp=G_addSp(numBg, ccp(sx,numSpY), picStr, {anchorCcp=ccp(1,0.5), childNum=1})
                    numSp:setScale(numScale)
                    sx = numSp:getPositionX()-G_getW(numSp)*numScale
                end

                -- 增加的奖励个数
                local str = getlocal("ac_hstqd_lbRewardAdd", {addPropNum})
                local vo = acHstqdVoApi:getAcVo()
                if vo and vo.version == 3 then
                    str = getlocal("ac_hstqd_lbRewardAdd_v3", {addPropNum})
                end
                
                G_addWrapLb(cellBg, ccp(numBg:getPositionX()+G_getW(numBg)/2, numBg:getPositionY()-G_getH(numBg)-5), str, G_getLS(20,18), 90, {anchorCcp=ccp(0.5, 1),lbType="center", childNum=1, fColor=G_ColorWhite})
            end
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

function acHstqdRewardUpSD:dispose()
    self.layerNum = nil
	self.cellHight = nil
	self.tv1 = nil

    if self.bgLayer and tolua.cast(self.bgLayer, "LuaCCScale9Sprite") then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil
end