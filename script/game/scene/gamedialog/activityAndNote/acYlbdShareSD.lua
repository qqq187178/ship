-- 银龙部队 分享列表
acYlbdShareSD=newSmallDialog:new()

function acYlbdShareSD:new(shareList)
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    nc.tvW = 540
    nc.shareList = shareList

	return nc
end

function acYlbdShareSD:disposeOther()
end

function acYlbdShareSD:initOtherParams(params)
    if params.bkg then
        self.bkg = params.bkg
    end
end

-- 判断某人是不是已经被分享过
function acYlbdShareSD:checkShared(uid)
    local isShared = false
    for k, v in pairs(self.shareList) do
        if (tonumber(v[1])==tonumber(uid)) then
            isShared = true
            do break end
        end
    end
    return isShared
end

function acYlbdShareSD:initContent()    
    -- -- 全部分享按钮
    -- local function shareFun()
    --     if G_checkClickEnable()==false then
    --         do return end
    --     else
    --         base.setWaitTime=G_getCurDeviceMillTime()
    --     end
    --     PlayEffect(audioCfg.mouseClick)

    --     local function reqCallBack(data)
    --         G_showTipsDialog(getlocal("shareSuccess"))
    --         self:close()
    --     end
    --     local canShareTb = {}
    --     for k, v in pairs(self.shareList) do
    --         if v[4] == 0 then
    --             table.insert(canShareTb, v[1])
    --         end
    --     end
    --     if SizeOfTable(canShareTb) <= 0 then
    --         G_showTipsDialog(getlocal("ac_ylbd_tips_shared"))
    --     else
    --         acYlbdVoApi:shareBoss(canShareTb, reqCallBack)
    --     end
    -- end
    -- local btnShare_all, btncMenu = G_addBtn(self.bgLayer, self.layerNum, ccp(self.dialogWidth/2, 20), getlocal("ac_ylbd_btn_shareAll"), "newUI_btn5.png", "newUI_btn5.png", shareFun, {anchorCcp=ccp(0.5, 0), childNum=1, touchNum=7})
    -- tv
    self.cellHeight = 102
    self.bkgHTb = bkgHTb

    local tvY = 20
    local tvX = self.dialogWidth/2-self.tvW/2
    
    local tvH = self.dialogHeight - 55 - tvY
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd1= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(self.tvW, tvH),nil)
    self.tv:setPosition(ccp(tvX, tvY))
    self.tv:setMaxDisToBottomOrTop(80)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-7)
    self.bgLayer:addChild(self.tv,2)

    -- 没数据的提示
    local noDataLb = G_addLb(self.bgLayer, ccp(self.dialogWidth/2, tvY+tvH/2), getlocal("platWar_noRecord"), G_getLS(20,18), {anchorCcp=ccp(0.5, 0.5), childNum=3})
    noDataLb:setVisible(SizeOfTable(self.shareList) <= 0)

    local touchBlockTop=G_addScale9Sp(self.bgLayer, ccp(0, self.dialogHeight - 50), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp=ccp(0,0), childNum=2, layerNum=self.layerNum, opacity=0, touchNum=6})
    local touchBlockBottom=G_addScale9Sp(self.bgLayer, ccp(0, tvY), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp=ccp(0,1), childNum=2, layerNum=self.layerNum, opacity=0, touchNum=6})
end

function acYlbdShareSD:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return #self.shareList
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
		tmpSize = CCSizeMake(self.tvW, self.cellHeight)
        return tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local memberData = self.shareList[idx+1]

        local cellBg = G_addScale9Sp(cell, ccp(self.dialogWidth/2, self.cellHeight), "newUI_bkg6.png", CCRect(10,10,1,1), CCSizeMake(self.tvW-15, self.cellHeight-5), {anchorCcp=ccp(0.5,1),childNum=1})
    
        -- 头像
        local params = {}
        params.posX = 60
        params.posY = cellBg:getPositionY()-G_getH(cellBg)/2
        params.headWidth = 75
        params.parent = cell
        params.pic = memberData[5] or 1
        params.border = memberData[6] or ""
        params.add = memberData[7] or ""
        G_addPhotoCommon(params, true)

        -- 玩家名字
        local nameLb = G_addWrapLb(cell, ccp(107, G_getH(cellBg)/2), memberData[2], G_getLS(20, 18), 150, {anchorCcp=ccp(0, 0.5), lbType="left", childNum=2})
    
        -- 战力值
        local valueLb = G_addLb(cell, ccp(nameLb:getPositionX()+G_getW(nameLb), G_getH(cellBg)/2), getlocal("world_war_power", {FormatNumber(tonumber(memberData[3]))}), G_getLS(20,18), {anchorCcp=ccp(0, 0.5), childNum=2})
        
        -- 分享按钮
        local function shareFun()
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            local uid = memberData[1]
            if memberData[4] == 1 then -- 已经分享过了
                G_showTipsDialog(getlocal("ac_ylbd_tips_shared"))
            else
                local function reqCallBack(data)
                    if data.members then
                        self.shareList = data.members
                    end
                    G_showTipsDialog(getlocal("shareSuccess"))
                end
                acYlbdVoApi:shareBoss({uid}, reqCallBack)
            end
        end
        local btnShare, btncMenu = G_addBtn(cellBg, self.layerNum, ccp(G_getW(cellBg)-76, G_getH(cellBg)/2), "", "ac_ylbd_btnShare2.png", "ac_ylbd_btnShare2.png", shareFun, {anchorCcp=ccp(0.5, 0.5), childNum=1, touchNum=7})

        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then

    end
end