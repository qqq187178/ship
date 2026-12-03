
-- 称号系统 所有属性展示
roleTitleAttDisplaySD=newSmallDialog:new()

function roleTitleAttDisplaySD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function roleTitleAttDisplaySD:dispose()

end

function roleTitleAttDisplaySD:initOtherParams(params)
    
end

function roleTitleAttDisplaySD:initContent()
    self:initLayer(self.contentBg)

    self.addTableViewForbidSp = true -- 增加屏蔽层
    self.tvForbidCfg = { {G_getPy(self.contentBg), G_getPy(self.contentBg)-G_getH(self.contentBg)}, 6}
end

function roleTitleAttDisplaySD:initLayer(layer)
    local cellHeight = 50
    local dataList = roleTitleVoApi:getAddAttList()
    local attTb = superEquipVoApi:getEquipAttUpForShow(dataList)
    local cellNum = SizeOfTable(attTb)
    local listTv = nil
    -- 显示部队列表
    local function showTvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return cellNum
        elseif fn=="tableCellSizeForIndex" then
            return CCSizeMake(self.conW, cellHeight)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            local bgSp = G_addScale9Sp(cell, ccp(self.conW/2,cellHeight/2), "newUI_bkg6.png", CCRect(13,13,2,2), CCSizeMake(self.conW, cellHeight), {anchorCcp=ccp(0.5,0.5),childNum=1})

            if idx % 2 == 1 then
                bgSp:setVisible(false)
            end

            local v = attTb[idx+1]

            local attNameLb = G_addLb(cell, ccp(50,cellHeight/2), getlocal("property_"..v[1]), G_getLS(20,16), {anchorCcp=ccp(0,0.5), childNum=2,})

            G_addLb(cell, ccp(370,cellHeight/2), redEquipVoApi:getEffectValueStr(v[1], v[2], nil, nil, 6), G_getLS(20,16), {anchorCcp=ccp(0,0.5), childNum=2,})

            return cell
        elseif fn=="ccTouchBegan" then
            return true
        elseif fn=="ccTouchMoved" then
        elseif fn=="ccTouchEnded"  then
        end
    end

    local hd=LuaEventHandler:createHandler(showTvCallBack)
    listTv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.conW,self.conH-10),nil)
    listTv:setPosition(0,5)
    listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    listTv:setMaxDisToBottomOrTop(50)
    layer:addChild(listTv)

    if cellNum < 1 then
        G_addWrapLb(layer, ccp(self.conW/2,self.conH/2), getlocal("tactical_pos_addAtt_no"), G_t4, 400, {anchorCcp=ccp(0.5,0.5), childNum=3, lbType="center", lbTypeV="center", fColor=G_ColorWhite})
    end
end


