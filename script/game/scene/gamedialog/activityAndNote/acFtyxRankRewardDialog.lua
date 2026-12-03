acFtyxRankRewardDialog=newSmallDialog:new()

function acFtyxRankRewardDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
    nc.dialogWidth = 540
    nc.dialogHeight = 710
    nc.cellHeightTb = {}

    G_ap("public/acZjbp/acZjbp")    --排行底图
    G_ap("public/acJtzdy/acJtzdyImage")     --排行奖励预览资源
    G_ap("public/acFtyx/acFtyx1")
    G_ap("boatImage/newUI2/newUI_iconFlicker")

	return nc
end

function acFtyxRankRewardDialog:initOtherParams(params)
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
    if params.iconInterval then
        self.iconInterval = params.iconInterval
    end
end


function acFtyxRankRewardDialog:initContent()
    local tvY = 20
    local tvH = self.dialogHeight-50-tvY
    self.eachRowIconNum = 5

    self.VoApi = acFtyxVoApi
    if self.type then
        local tmp1,voapi = activityVoApi2:getAcData(self.type)
        self.VoApi = voapi
    end

    self.vo= self.VoApi:getAcVo()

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
function acFtyxRankRewardDialog:initCellH()
    local rankList = self:getRankList()
    for k, v in pairs(rankList) do
        local cellH = 175
        local rFormat
        if self.noFormatR == true then
            rFormat = v.r
        else
            rFormat = FormatItem(v.r, nil, true)
        end

        local totalRows = math.ceil(#rFormat/self.eachRowIconNum)
        if #rFormat > self.eachRowIconNum then
            cellH = cellH + (totalRows - 1)*90
        end
        self.cellHeightTb[k] = cellH
    end
end

function acFtyxRankRewardDialog:getRankList()
    local rData = self.vo.acCfg.rankList
    if self.rankRCfg and SizeOfTable(self.rankRCfg) > 0 then
        rData = self.rankRCfg
    end
    return rData
end

function acFtyxRankRewardDialog:eventHandler(handler,fn,idx,cel)
    local rankList = self:getRankList()
    if fn=="numberOfCellsInTableView" then
        if(next(rankList)==nil)then
            return 0
        end
        return #rankList
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(535, self.cellHeightTb[idx+1])
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local function cellClick()
            -- body
        end
        local cellH = self.cellHeightTb[idx+1]
        local cellIdx = idx+1
        local rankRData = rankList[cellIdx]
        local rd
        if self.noFormatR == true then
            rd = rankRData.r
        else
            rd = FormatItem(rankRData.r, nil, true)
        end

        local rdLen = #rd
        local bkg,tFloor
        local bW,bH = 530,cellH-5

        local bgstr = "ac_zjbp_task_sc9.png"
        bkg = LuaCCScale9Sprite:createWithSpriteFrameName(bgstr, CCRect(14, 14, 1, 1),function()end)
        bkg:setPosition(ccp(535 / 2+2.5, cellH / 2))
        bkg:setContentSize(CCSize(bW, bH))
        cell:addChild(bkg)
        if cellIdx <= 3 and (self.type and self.type ~= "xplr" and self.type ~= "jrhd") then
            local rankicon = "acJtzdy_rankRwdBg"..cellIdx..".png"
            tFloor = G_addSp(bkg, ccp(bW /2, bH), rankicon, {anchorCcp=ccp(0.5, 1)})
        else
            tFloor = LuaCCScale9Sprite:createWithSpriteFrameName("ac_ftyx_fsc9.png", CCRect(32.5, 10, 1, 10),function()end)
            tFloor:setAnchorPoint(ccp(0.5,1))
            tFloor:setPosition(bW / 2,bH)
            tFloor:setContentSize(CCSize(260,30))
            bkg:addChild(tFloor)
        end 

        local str = ""
        if self.titleTb and self.titleTb[cellIdx] then
            str = self.titleTb[cellIdx]
        elseif self.type and self.type == "xplr" then
            str = getlocal("ac_xplr_titleDraw", {rankRData.needNum})
        elseif self.type and self.type == "qxzz" then
            local Numstr = rankRData.t[1].."-"..rankRData.t[2]
            if rankRData.t[2] == 99999 then
                Numstr = rankRData.t[1].."+"
            end
            if rankRData.t[1] == rankRData.t[2] then
                Numstr = rankRData.t[1]
            end
            str = getlocal("ac_ftyx_rank_title1",{Numstr})
        else
            local Numstr = rankRData.rank[1].."-"..rankRData.rank[2]
            if rankRData.rank[2] == 99999 then
                Numstr = rankRData.rank[1].."+"
            end
            if rankRData.rank[1] == rankRData.rank[2] then
                Numstr = rankRData.rank[1]
            end
            str = getlocal("ac_ftyx_rank_title1",{Numstr})
        end
        G_addWrapLb(tFloor, ccp(tFloor:getContentSize().width/2, tFloor:getContentSize().height/2),str,20,G_getW(tFloor),{anchorCcp=ccp(0.5, 0.5), lbType="center"})

        local tabNum = SizeOfTable(rd)
        local itemW1 = 80
        local midW1 = 10
        local sx = 180
        -- 奖励展示
        if self.type == "yylm" or self.type == "jrhd" then
            local rows = math.ceil(rdLen/self.eachRowIconNum)
            local iconBeginX = (G_getW(bkg) - (self.eachRowIconNum*itemW1) - (self.eachRowIconNum-1)*midW1)/2 + itemW1/2
            local iconBeginY = G_getH(bkg) - 55 - itemW1/2
            for i = 1, rows, 1 do
                for j = 1, self.eachRowIconNum, 1 do
                    local iconIndex = (i-1)*self.eachRowIconNum + j
                    if rd[iconIndex] then
                        local itemInfo = rd[iconIndex]
                        local iconX = iconBeginX + (j-1)*(itemW1+midW1)
                        local iconY = iconBeginY - (i-1)*(itemW1+midW1)
    
                        local icon,iconScale,iconBg
                        local function checkTvScroll()
                            if self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                                return true
                            else
                                return false
                            end
                        end
                        icon,iconScale,iconBg = G_getItemIcon(itemInfo,itemW1,true,self.layerNum,checkTvScroll)
                        icon:setTouchPriority(-(self.layerNum-1)*20-2)
                        icon:setAnchorPoint(ccp(0.5, 0.5))
                        icon:setPosition(iconX, iconY)
                        bkg:addChild(icon)
                        
                        if itemInfo.num > 0 then
                            local numLb=GetTTFLabel("x"..FormatNumber(itemInfo.num),22/iconScale)
                            numLb:setAnchorPoint(ccp(1,0))
                            numLb:setTag(88)
                            numLb:setPosition(icon:getContentSize().width-5,5)
                            icon:addChild(numLb)
                        end

                        if itemInfo.isflash then
                            G_addRectFlicker3(bkg,itemInfo.isflash,itemW1,itemW1,ccp(iconX, iconY),5)
                        end
                
                        if itemInfo.type == "p" then
                            G_showPropDetail2(itemInfo.key,icon,nil,nil,self.layerNum,88,0)
                        end
                    end
                end
            end
        else
            local iconInterval = 10
            if self.iconInterval then
                iconInterval = self.iconInterval
            end
            local posXTb = G_getIconSequencePosx(2,itemW1 + iconInterval,self.conW/2,tabNum)
            for k,v in pairs(rd) do
                local icon,iconScale,iconBg
                local function checkTvScroll()
                    if self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                        return true
                    else
                        return false
                    end
                end
                icon,iconScale,iconBg = G_getItemIcon(v,itemW1,true,self.layerNum,checkTvScroll)
                icon:setTouchPriority(-(self.layerNum-1)*20-2)
                icon:setAnchorPoint(ccp(0.5,0))
                icon:setPosition(posXTb[k],35)
                bkg:addChild(icon)
                if v.num > 0 then
                    local numLb=GetTTFLabel("x"..FormatNumber(v.num),22/iconScale)
                    numLb:setAnchorPoint(ccp(1,0))
                    numLb:setTag(88)
                    numLb:setPosition(icon:getContentSize().width-5,5)
                    icon:addChild(numLb)
                end

                if v.type == "xplr" and string.sub(v.key, 1, 2) == "pr" then -- 特权图标
                    iconBg:setOpacity(0)
                    G_addSp(icon, getCenterPoint(icon), "ac_xplr_prIconBg.png", {anchorCcp=ccp(0.5, 0.5), childNum=-1})
                end
        
                if v.type == "p" then
                    G_showPropDetail2(v.key,icon,nil,nil,self.layerNum,88,0)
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

function acFtyxRankRewardDialog:dispose()
    G_rp("public/acZjbp/acZjbp")
    G_rp("public/acJtzdy/acJtzdyImage")
    G_rp("public/acFtyx/acFtyx1")
    G_rp("boatImage/newUI2/newUI_iconFlicker")

    if self.bgLayer and tolua.cast(self.bgLayer, "LuaCCScale9Sprite") then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil
end




