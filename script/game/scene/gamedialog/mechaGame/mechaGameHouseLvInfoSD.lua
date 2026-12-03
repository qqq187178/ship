-- 领地玩法 回收队等级信息弹板
mechaGameHouseLvInfoSD=newSmallDialog:new()

function mechaGameHouseLvInfoSD:new(isSelf, resIndex, closeCallFunc)
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function mechaGameHouseLvInfoSD:disposeOther() 

end

function mechaGameHouseLvInfoSD:initContent()
    local tvBg = G_addScale9Sp(self.bgLayer, ccp(self.dialogWidth/2, self.dialogHeight-50), "BlackAlphaBg.png", CCRect(10,10,1,1), CCSizeMake(self.dialogWidth-15, self.dialogHeight-75), {anchorCcp=ccp(0.5, 1), chilNum=1})
    tvBg:setOpacity(0)

    local teamLvCfg = mechaGameVoApi:getConfig("mainList")
    local fontSize=20

    local tvTitleBg=G_addScale9Sp(tvBg, ccp(G_getW(tvBg)/2, G_getH(tvBg)), "BlackAlphaBg.png", CCRect(10,10,1,1), CCSizeMake(G_getW(tvBg), 55), {anchorCcp=ccp(0.5, 1), chilNum=1})
    tvTitleBg:setOpacity(0)

    local titleLbY= G_getH(tvTitleBg)/2
    local titleTb = {
        getlocal("ac_ryml_lb4"),
        getlocal("mechaGame_lb_goodsLv"),
        getlocal("mechaGame_lb_shipNum")
    }
    local columnNum, rowNum = SizeOfTable(titleTb), SizeOfTable(teamLvCfg)
    local columnW = G_getW(tvBg)/columnNum
    local titleColor = G_subTitleColor

    -- 属性标题
    for i = 1, columnNum, 1 do
        local lbX = columnW/2 + (i - 1) * columnW
        local titleStr = titleTb[i]
        G_addWrapLb(tvTitleBg, ccp(lbX, titleLbY), titleStr, G_getLS(18,14), columnW - 5, {anchorCcp=ccp(0.5,0.5), lbType="center", fColor=titleColor})
    end

    local tvSize=CCSizeMake(G_getW(tvBg), tvTitleBg:getPositionY()-tvTitleBg:getContentSize().height-5)
    local cellW,cellH=tvSize.width,45

    local function tvCallBack(handler,fn,index,cel)
        if fn=="numberOfCellsInTableView" then
            return rowNum
        elseif fn=="tableCellSizeForIndex" then
            return  CCSizeMake(cellW,cellH)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            local cellBg=LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg3.png",CCRect(14,14,1,1),function()end)
            cellBg:setContentSize(CCSizeMake(cellW,cellH))
            cellBg:setPosition(cellW/2,cellH/2)
            cell:addChild(cellBg)

            if index%2==0 then
                cellBg:setOpacity(255)
            else
                cellBg:setOpacity(0)
            end

            local houseLv = index + 1

            -- 每级属性值
            local attributeLbY= G_getH(cellBg)/2
            local attributeLbColor = G_ColorWhite
            local mainLv = mechaGameVoApi:getMainLv()

            local isCurLv = (mainLv == (houseLv))

            -- 回收队等级
            local lvLb = G_addWrapLb(cellBg, ccp(columnW/2 , attributeLbY), houseLv, G_getLS(18,14), columnW - 5, {anchorCcp=ccp(0.5,0.5), lbType="center", fColor=attributeLbColor})
            if isCurLv then
                lvLb:setColor(G_ColorGreenNew)
            end

            -- 箱子等级范围
            local houseCfg = mechaGameVoApi:getMainLvCfg(houseLv)
            local rangeCfg = houseCfg.lvRangeShow
            local lbRangeStr = ""
            if #rangeCfg > 1 then
                lbRangeStr = G_LV()..getlocal("local_war_time", rangeCfg)
            else
                lbRangeStr = G_LV()..rangeCfg[1]
            end
            local lbRange = G_addWrapLb(cellBg, ccp(columnW/2 + columnW, attributeLbY), lbRangeStr, G_getLS(18,14), columnW - 5, {anchorCcp=ccp(0.5, 0.5), childNum=2, lbType="center", fColor=attributeLbColor})

            if isCurLv then
                lbRange:setColor(G_ColorGreenNew)
            end

            -- 船的购买数量上限
            local limitV = houseCfg.buyCargo
            local buyLimitLb = G_addWrapLb(cellBg, ccp(columnW/2 + 2*columnW, attributeLbY), limitV, G_getLS(18,14), columnW - 5, {anchorCcp=ccp(0.5, 0.5), childNum=2, lbType="center", fColor=attributeLbColor})
            if isCurLv then
                buyLimitLb:setColor(G_ColorGreenNew)
            end

            return cell
        elseif fn=="ccTouchBegan" then
            return true
        elseif fn=="ccTouchMoved" then
        elseif fn=="ccTouchEnded" then
        end
    end
    local hd=LuaEventHandler:createHandler(tvCallBack)
    local tv=LuaCCTableView:createWithEventHandler(hd,tvSize,nil)
    tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    tv:setMaxDisToBottomOrTop(100)
    tv:setPosition(0,3)
    tvBg:addChild(tv)
end