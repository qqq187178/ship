-- 许愿池 抽奖记录弹板
acXycDrawLogSD=newSmallDialog:new()

function acXycDrawLogSD:new(report)
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    nc.report = report or {}
    nc.tvW = 540

	return nc
end

function acXycDrawLogSD:disposeOther()
end

function acXycDrawLogSD:initOtherParams(params)
    if params.bkg then
        self.bkg = params.bkg
    end
    
    if params.bottomDeco then
        self.bottomDeco = params.bottomDeco
    end

    if params.closeBtnPic then
        self.closeBtnPic = params.closeBtnPic
    end
end

function acXycDrawLogSD:initContent()
    -- 标题
    local subTitleBg = G_addSp(self.contentBg, ccp(self.conW*0.5, self.conH-10), "ac_xyc_subTitleBg.png", {anchorCcp=ccp(0.5, 1), childNum=0})
    local rTilteLb = G_addLb(subTitleBg, ccp(G_getW(subTitleBg)*0.5, G_getH(subTitleBg)-19), getlocal("ac_xyc_lb_roomTitle", {acXycVoApi:getCurRoomId()}), G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5)})

    -- 一行描述
    -- local botDescLb = G_addWrapLb(self.bgLayer, ccp(self.dialogWidth/2, 20), getlocal("allianceWar2_limitNumLog",{20}), G_getLS(20,18), self.dialogWidth-20, {anchorCcp=ccp(0.5, 0),lbType="center", childNum=1, fColor=ccc3(227, 139, 105)})
    -- tv
    self.cellHeight = 110

    -- local tvY = botDescLb:getPositionY()+G_getH(botDescLb)+15
    local tvY = 5
    local tvX = self.conW/2-self.tvW/2
    
    local tvH = subTitleBg:getPositionY()-G_getH(subTitleBg) - tvY
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd1= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(self.tvW, tvH),nil)
    self.tv:setPosition(ccp(tvX, tvY))
    self.tv:setMaxDisToBottomOrTop(80)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-7)
    self.contentBg:addChild(self.tv,2)

    -- 没数据的提示
    local noDataLb = G_addLb(self.bgLayer, ccp(self.dialogWidth/2, tvY+tvH/2), getlocal("platWar_noRecord"), G_getLS(20,18), {anchorCcp=ccp(0.5, 0.5), childNum=3})
    noDataLb:setVisible(SizeOfTable(self.report) <= 0)

    local touchBlockTop=G_addScale9Sp(self.bgLayer, ccp(0, self.dialogHeight - 50), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp=ccp(0,0), childNum=2, layerNum=self.layerNum, opacity=0, touchNum=6})
    local touchBlockBottom=G_addScale9Sp(self.bgLayer, ccp(0, tvY), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp=ccp(0,1), childNum=2, layerNum=self.layerNum, opacity=0, touchNum=6})
end

function acXycDrawLogSD:eventHandler(handler,fn,idx,cel)
    local len = #self.report
    if fn=="numberOfCellsInTableView" then
        return len
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
		tmpSize = CCSizeMake(self.tvW, self.cellHeight)
        return tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local bgY = self.cellHeight
        local bkgW, bgHeight = self.tvW, self.cellHeight - 5
        local cellData = self.report[len-idx]
        local lbSize = G_getLS(20, 18)

        -- 背景
        local bgPic = "ac_xyc_cellBg.png"
        local cellBkg = G_addScale9Sp(cell, ccp(self.tvW/2, self.cellHeight), bgPic, CCRect(10,10,1,1), CCSizeMake(bkgW-15, bgHeight), {anchorCcp=ccp(0.5,1),childNum=1})

        local pInfo = cellData.playerData
        -- 头像
        local headData = string.split(pInfo[4], "-")
        local params = {}
        params.posX = 15
        params.posY = bgHeight/2+42.5
        params.headWidth = 85
        params.parent = cellBkg
        params.pic = headData[1] or 1
        params.border = headData[2] or ""
        params.add = headData[3] or ""
        G_addPhotoCommon(params)

        -- 区服、玩家名字
        local lbX = 110
        local serName = GetServerNameByID(pInfo[3], true) --服务器名字
        local userName = pInfo[2] or " "
        local serNameLb = G_addLb(cellBkg, ccp(lbX, bgHeight - 35), serName, lbSize, {anchorCcp=ccp(0, 0.5), childNum=2, fColor=G_subTitleColor})
        local usernameLb = G_addLb(cellBkg, ccp(serNameLb:getPositionX()+G_getW(serNameLb)+10, serNameLb:getPositionY()), userName, lbSize, {anchorCcp=ccp(0, 0.5), childNum=2})

        -- 时间
        local ts = pInfo[5]
        local timeLb = G_addLb(cellBkg, ccp(lbX, usernameLb:getPositionY()-G_getH(usernameLb)/2-10), G_getDataTimeStr(ts), lbSize, {anchorCcp=ccp(0, 1), childNum=2})

        -- 奖励
        local superRInfo = FormatItem(acXycVoApi:getAcCfg("spProp"))[1]
        local rewards = FormatItem(cellData.reward)
        local showReward = rewards[1]
        for k, v in pairs(rewards) do
            if v.type == "xyc" and v.key == superRInfo.key then
                hasSuperR = true
                showReward = superRInfo
                do break end
            end
        end
        local iconSize = 80
        G_addItem(cellBkg,self.layerNum,ccp(450, bgHeight/2),iconSize,showReward,{isShowNum=true,anchorCcp=ccp(0.5,0.5),childNum=3,touchNum=3})

        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then

    end
end