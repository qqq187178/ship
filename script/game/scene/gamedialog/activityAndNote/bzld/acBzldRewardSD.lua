-- 地心挖掘 奖励预览弹板
acBzldRewardSD=newSmallDialog:new()

function acBzldRewardSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    nc.cellHeightTb = {}
    -- G_ap("public/serverSeaWarTeam/asSameAsJianDui_UI_1",1)

	return nc
end

function acBzldRewardSD:initOtherParams(params)
    self.type = params.type
    if params.titleTb then
        self.titleTb = params.titleTb
    end
    if params.rankList then
        self.rankRCfg = params.rankList
    end
    if params.noFormatR then
        self.noFormatR = params.noFormatR
    end
    if params.addDescTb then
        self.addDescTb = params.addDescTb
    end
    if params.iconInterval then
        
    end
end


function acBzldRewardSD:initContent()
    local tvY = 20
    local tvH = self.dialogHeight-55-tvY
    self.eachRowIconNum = 4
    self.iconInterval = 30  -- 增加道具间距（从20改为30）

    self:initCellH()

    local function callBack(...)
        return self:eventHandler(...)
    end
    
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.dialogWidth, tvH),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(0,tvY))
    self.bgLayer:addChild(self.tv)

    -- 防止点穿
    local touchBlockTop=G_addScale9Sp(self.bgLayer, ccp(self.dialogWidth/2, tvY + tvH), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp=ccp(0.5,0), childNum=1, layerNum=self.layerNum, opacity=0, touchNum=7})
    local touchBlockBottom=G_addScale9Sp(self.bgLayer, ccp(self.dialogWidth/2, tvY), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp=ccp(0.5,1), childNum=1, layerNum=self.layerNum, opacity=0, touchNum=7})

end

-- 每个cell的高度
function acBzldRewardSD:initCellH()
    local rankList = self:getRankList()
    for k, v in pairs(rankList) do
        local cellH = 195  -- 增加基础高度（从175改为195，为积分文字留出空间）
        local rFormat
        if self.noFormatR == true then
            rFormat = v
        else
            rFormat = FormatItem(v, nil, true)
        end

        local totalRows = math.ceil(#rFormat/self.eachRowIconNum)
        if #rFormat > self.eachRowIconNum then
            cellH = cellH + (totalRows - 1)*110  -- 增加行间距（从90改为110）
        end
        self.cellHeightTb[k] = cellH
    end
end

function acBzldRewardSD:getRankList()
    if self.rankRCfg and SizeOfTable(self.rankRCfg) > 0 then
        rData = self.rankRCfg
    end
    return rData
end

function acBzldRewardSD:eventHandler(handler,fn,idx,cel)
    local rankList = self:getRankList()
    if fn=="numberOfCellsInTableView" then
        if(next(rankList)==nil)then
            return 0
        end
        return #rankList
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(self.dialogWidth, self.cellHeightTb[idx+1])
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local function cellClick()
            -- body
        end
        local cellH = self.cellHeightTb[idx+1]
        local cellIdx = idx+1
        local rewardData = rankList[cellIdx]
        local rd
        if self.noFormatR == true then
            rd = rewardData
        else
            rd = FormatItem(rewardData, nil, true)
        end

        local rdLen = #rd
        local bW,bH = 525,cellH-5

        local bgstr = "newUI_bkg6.png"
        local bkg = LuaCCScale9Sprite:createWithSpriteFrameName(bgstr, CCRect(14, 14, 1, 1),function()end)
        bkg:setAnchorPoint(ccp(0.5, 1))
        bkg:setPosition(ccp(self.dialogWidth/2, cellH))
        bkg:setContentSize(CCSize(bW, bH))
        cell:addChild(bkg)

        local tFloor = G_addSp(bkg, ccp(G_getW(bkg)/2,G_getH(bkg)), "newUI_titleBkg3.png", {noTouch=true,anchorCcp=ccp(0.5,1)})
        local str = ""
        if self.titleTb and self.titleTb[cellIdx] then
            str = self.titleTb[cellIdx]
        end
        G_addWrapLb(tFloor, ccp(tFloor:getContentSize().width/2, tFloor:getContentSize().height/2),str,20,G_getW(tFloor),{anchorCcp=ccp(0.5, 0.5), lbType="center"})

        -- -- 描述
        -- local addDesc = getlocal("ac_dxwj_lb_rDesc")
        -- if self.addDescTb and self.addDescTb[cellIdx] then
        --     addDesc = self.addDescTb[cellIdx]
        -- end
        -- G_addWrapLb(tFloor, ccp(tFloor:getContentSize().width/2, -2),addDesc,20,G_getW(tFloor),{anchorCcp=ccp(0.5, 1), lbType="center", fColor=G_ColorYellowPro})

        local itemW1 = 80
        local midW1 = self.iconInterval  -- 使用配置的间距（30）
        local sx = 180
        -- 奖励展示
        local rowNum = math.min(self.eachRowIconNum, rdLen)
        local rows = math.ceil(rdLen/rowNum)
        local iconBeginX = (G_getW(bkg) - (rowNum*itemW1) - (rowNum-1)*midW1)/2 + itemW1/2
        local iconBeginY = G_getH(bkg) - 65 - itemW1/2
        local rowInterval = 110  -- 行间距（与 initCellH 中的值保持一致）

        for i = 1, rows, 1 do
            for j = 1, rowNum, 1 do
                local iconIndex = (i-1)*rowNum + j
                if rd[iconIndex] then
                    local itemInfo = rd[iconIndex]
                    local iconX = iconBeginX + (j-1)*(itemW1+midW1)
                    local iconY = iconBeginY - (i-1)*rowInterval  -- 使用新的行间距

                    -- local icon,iconScale,iconBg
                    -- local function checkTvScroll()
                    --     if self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                    --         return true
                    --     else
                    --         return false
                    --     end
                    -- end
                    -- icon,iconScale,iconBg = G_getItemIcon(itemInfo,itemW1,true,self.layerNum,checkTvScroll)
                    -- icon:setTouchPriority(-(self.layerNum-1)*20-2)
                    -- icon:setAnchorPoint(ccp(0.5, 0.5))
                    -- icon:setPosition(iconX, iconY)
                    -- bkg:addChild(icon)
                    
                    -- if itemInfo.num > 0 then
                    --     local numLb=GetTTFLabel("x"..FormatNumber(itemInfo.num),22/iconScale)
                    --     numLb:setAnchorPoint(ccp(1,0))
                    --     numLb:setTag(88)
                    --     numLb:setPosition(icon:getContentSize().width-5,5)
                    --     icon:addChild(numLb)
                    -- end

                    -- if itemInfo.isflash then
                    --     G_addRectFlicker3(bkg,itemInfo.isflash,itemW1,itemW1,ccp(iconX, iconY),5)
                    -- end
            
                    local showFdj = false
                    -- if itemInfo.type == "p" then
                    --     -- G_showPropDetail2(itemInfo.key,icon,nil,nil,self.layerNum,88,0)
                    --     showFdj = true
                    -- end

                    G_addItem(bkg, self.layerNum, ccp(iconX, iconY), itemW1, itemInfo, {anchorCcp=ccp(0.5, 0.5),touchNum=2,isShowNum=true, childNum=1})

                    -- 在道具图标下方显示积分
                    if itemInfo.extend then
                        local score = itemInfo.extend
                        local scoreStr = "+" .. score
                        local scoreLb = GetTTFLabel(scoreStr, 20)
                        scoreLb:setAnchorPoint(ccp(0.5, 1))
                        scoreLb:setPosition(ccp(iconX, iconY - itemW1/2))
                        scoreLb:setColor(G_ColorGreen)
                        bkg:addChild(scoreLb)
                    end
                end
            end
        end

        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then

    elseif fn=="ccTouchEnded"  then
       
    end
end

function acBzldRewardSD:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil
    -- G_rp("public/serverSeaWarTeam/asSameAsJianDui_UI_1",1)
end