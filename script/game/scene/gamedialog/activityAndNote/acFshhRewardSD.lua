acFshhRewardSD=newSmallDialog:new()

function acFshhRewardSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
    nc.dialogWidth = 540
    nc.dialogHeight = 746
    self.rewardPreviewData = {}
    nc.addTableViewForbidSp = true -- 增加屏蔽层
    self.tvForbidCfg = { {nc.dialogHeight - 50, 15}, 8}
	return nc
end

function acFshhRewardSD:initOtherParams(params)
    self.type = params.type
end

function acFshhRewardSD:initContent()
    local function callBack(...)
        return self:eventHandler(...)
    end
    self.vo = acFshhVoApi:getAcVo()
    local tvH = self.dialogHeight - 50
    self.rewardPreviewData = self.dataTb.reward
    self.titleStrTab = self.dataTb.titleStrTab
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.dialogWidth, tvH - 15),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-8)
    self.tv:setPosition(ccp(0,15))
    self.bgLayer:addChild(self.tv)
end

function acFshhRewardSD:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        if(next(self.rewardPreviewData)==nil)then
            return 0
        end
        return #self.rewardPreviewData
    elseif fn=="tableCellSizeForIndex" then
        local index = idx + 1
        local cellData = self.rewardPreviewData[index]
        local h = self:getCellH(index,cellData)
        return  CCSizeMake(self.dialogWidth,h)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local function cellClick()
            -- body
        end
        local index = idx + 1
        local titleStr = {getlocal("ac_lpbx_lp_title1_v1"),getlocal("ac_lpbx_lp_title2_v1")}
        if self.titleStrTab then
            titleStr = self.titleStrTab
        end
        local cellData = self.rewardPreviewData[index]
        local h = self:getCellH(index,cellData) - 5

        local bgWidth = 524
        if cellData then
            local bH = self:getCellH(index,cellData) - 5
            local bkg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg6.png", CCRect(9, 9, 2, 2),function()end)
            bkg:setAnchorPoint(ccp(0.5, 0.5))
            bkg:setContentSize(CCSize(bgWidth,bH))
            bkg:setPosition(ccp(self.dialogWidth / 2,bH / 2))
            local bW,bH,bX,By = G_getW(bkg),G_getH(bkg),G_getPx(bkg),G_getPy(bkg)
            local tif = LuaCCScale9Sprite:createWithSpriteFrameName("ac_ftyx_fsc9.png", CCRect(32.5, 10, 1, 10),function()end)
            tif:setAnchorPoint(ccp(0.5,1))
            tif:setPosition(bW / 2,bH)
            tif:setContentSize(CCSize(260,30))
            bkg:addChild(tif)
            cell:addChild(bkg)
            local tx,ty = 130,15
            local title = G_addWrapLb(tif, ccp(tx,ty),titleStr[index],G_getLS(22,18),260,{anchorCcp=ccp(0.5,0.5),lbType = "center"})
            local colNum = 5

            if index == 1 then
                local title = G_addWrapLb(tif, ccp(tx,ty - 30),getlocal("ac_fshh_kill_tips_v" ..acFshhVoApi:getTextVer()),G_getLS(20,18),G_SW,{anchorCcp=ccp(0.5,0.5),lbType = "center"})
            end
            -- bkg:setContentSize(CCSize(bgWidth,bH))
            -- bkg:setPosition(ccp(self.dialogWidth / 2, bH / 2))
            tif:setPosition(bW / 2,bH)
            title:setPosition(tx,ty)
            local offsetX = 56
            local midW1 = 23
            local midY = 25
            local offsetY = index == 1 and 110 or 85
            local width = 80
            for k,v in pairs(cellData) do
                local icon,iconScale
                icon,iconScale = G_getItemIcon(v,width,true,self.layerNum)
                icon:setTouchPriority((- (self.layerNum - 1) * 20 - 7))
                icon:setAnchorPoint(ccp(0.5,0.5))
                local j = k 
                if k > colNum then
                    j = k % colNum
                    if j == 0 then
                        j = colNum
                    end
                end
                local y  = (math.ceil(k / colNum) - 1) * (width+midY) + offsetY
                icon:setPosition(ccp(offsetX+(j-1)*(width+midW1),bH - y ))
                bkg:addChild(icon)
                local numLb=GetTTFLabel("x"..FormatNumber(v.num),22/iconScale)
                numLb:setAnchorPoint(ccp(1,0))
                numLb:setTag(88)
                numLb:setPosition(icon:getContentSize().width-5,5)
                icon:addChild(numLb)
                if v.type == "p" then
                    G_showPropDetail2(v.key,icon,nil,nil,self.layerNum + 1,88,0)
                end
            end
            return cell
        end
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then

    elseif fn=="ccTouchEnded"  then
       
    end
end

function acFshhRewardSD:getCellH(index,cellData)
    local num = math.ceil(SizeOfTable(cellData) / 5)
    local of = index == 1 and 30 or 5
    return  48 + num * 105 + of
end




