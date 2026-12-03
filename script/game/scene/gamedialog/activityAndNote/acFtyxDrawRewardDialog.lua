acFtyxDrawRewardDialog=newSmallDialog:new()

function acFtyxDrawRewardDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
    nc.dialogWidth = 540
    nc.dialogHeight = 720
    self.rewardPreviewData = {}
    nc.addTableViewForbidSp = true -- 增加屏蔽层
    self.tvForbidCfg = { {nc.dialogHeight - 50, 15}, 8}
	return nc
end

function acFtyxDrawRewardDialog:initOtherParams(params)
    self.type = params.type
end

function acFtyxDrawRewardDialog:initContent()
    local function callBack(...)
        return self:eventHandler(...)
    end
    local tvH = self.dialogHeight - 50
    self.VoApi = acFtyxVoApi
    if self.type and self.type == "jjry" then
        self.VoApi = acJjryVoApi
    end
    self.rewardPreviewData = self.VoApi:getRewardPreViewData()
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.dialogWidth, tvH - 15),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(0,15))
    self.bgLayer:addChild(self.tv)
end

function acFtyxDrawRewardDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        if(next(self.rewardPreviewData)==nil)then
            return 0
        end
        return #self.rewardPreviewData
    elseif fn=="tableCellSizeForIndex" then
        local index = idx + 1
        if index == 1 then
            return  CCSizeMake(self.dialogWidth, 135)
        elseif index == 2 then
            local cellData = self.rewardPreviewData[index]
            local rd = FormatItem(cellData, nil, true)
            local num = math.ceil(SizeOfTable(rd) / 5)
            return  CCSizeMake(self.dialogWidth, 38 + num * 90 + 5)
        elseif index == 3 then
            return  CCSizeMake(self.dialogWidth, 1120 + 5)
        end
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local function cellClick()
            -- body
        end
        local index = idx + 1
        local sizeArr = {130,220,230}
        local titleStr = {getlocal("ac_ftyx_reward_title"),getlocal("ac_ftyx_lottery_reward_title"),getlocal("ac_ftyx_lucky_reward_title")}
        local cellData = self.rewardPreviewData[index]
        local bgWidth = 524
        if cellData then
            local bkg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg6.png", CCRect(9, 9, 2, 2),function()end)
            bkg:setAnchorPoint(ccp(0.5, 0.5))
            bkg:setContentSize(CCSize(bgWidth,sizeArr[index]))
            bkg:setPosition(ccp(self.dialogWidth / 2, sizeArr[index] / 2))
            local bW,bH,bX,By = G_getW(bkg),G_getH(bkg),G_getPx(bkg),G_getPy(bkg)
            local tif = LuaCCScale9Sprite:createWithSpriteFrameName("ac_ftyx_fsc9.png", CCRect(32.5, 10, 1, 10),function()end)
            tif:setAnchorPoint(ccp(0.5,1))
            tif:setPosition(bW / 2,bH)
            tif:setContentSize(CCSize(260,30))
            bkg:addChild(tif)
            cell:addChild(bkg)
            local tx,ty = 130,15
            local title = G_addWrapLb(tif, ccp(tx,ty),titleStr[index],G_getLS(22,18),260,{anchorCcp=ccp(0.5,0.5),lbType = "center"})
            if index == 1 then
                local rd = FormatItem(cellData, nil, true)
                local icon,iconScale = G_getItemIcon(rd[1],80,true,self.layerNum)
                local numLb=GetTTFLabel("x"..FormatNumber(rd[1].num),22/iconScale)
                icon:setTouchPriority((- (self.layerNum - 1) * 20 - 7))
                icon:setPosition(ccp(bW / 2,bH / 2 - 15))
                bkg:addChild(icon)
                numLb:setAnchorPoint(ccp(1,0))
                numLb:setTag(88)
                numLb:setPosition(icon:getContentSize().width-5,5)
                icon:addChild(numLb)
            elseif index == 2 then
                local rd = FormatItem(cellData, nil, true)
                local num = math.ceil(SizeOfTable(rd) / 5)
                local bH = 38 + num * 90
                bkg:setContentSize(CCSize(bgWidth,bH))
                bkg:setPosition(ccp(self.dialogWidth / 2, bH / 2))
                tif:setPosition(bW / 2,bH)
                title:setPosition(tx,ty)
                local offsetX = 60
                local midW1 = 25
                local midY = 10
                local offsetY = 85
                local width = 80
                for k,v in pairs(rd) do
                    local icon,iconScale
                    icon,iconScale = G_getItemIcon(v,width,true,self.layerNum)
                    icon:setTouchPriority((- (self.layerNum - 1) * 20 - 7))
                    icon:setAnchorPoint(ccp(0.5,0.5))
                    local j = k 
                    if k > 5 then
                        j = k % 5
                        if j == 0 then
                            j = 5
                        end
                    end
                    local y  = (math.ceil(k / 5) - 1) * (width+midY) + offsetY
                    icon:setPosition(ccp(offsetX+(j-1)*(width+midW1),bH - y ))
                    bkg:addChild(icon)
                    local numLb=GetTTFLabel("x"..FormatNumber(v.num),22/iconScale)
                    numLb:setAnchorPoint(ccp(1,0))
                    numLb:setTag(88)
                    numLb:setPosition(icon:getContentSize().width-5,5)
                    icon:addChild(numLb)
                    if v.type == "p" then
                        G_showPropDetail2(v.key,icon,nil,nil,self.layerNum,88,0)
                    end
                end
            elseif index == 3 then
                local offsetX = 60
                local midW1 = 25
                local offsetY = 105
                local bH = 1120
                bkg:setContentSize(CCSize(bgWidth,bH))
                bkg:setPosition(ccp(self.dialogWidth / 2, bH / 2))
                tif:setPosition(bW / 2,bH)
                title:setPosition(tx,ty)
                local title2 = G_addWrapLb(bkg, ccp(bW / 2,bH - 48),getlocal("ac_ftyx_lucky_reward_tips"),G_getLS(20,16),self.dialogWidth - 4,{anchorCcp=ccp(0.5, 0.5),lbType = "center"})
                for k,v in pairs(cellData) do
                    local str = "ac_ftyx_p" .. k ..".png"
                    if self.type and self.type == "jjry" then
                        str = "ac_jjry_p" .. k ..".png"
                    end
                    local j = k 
                    if k > 5 then
                        j = k - 5
                        offsetY = 190
                    end
                    local pos = ccp(offsetX+(j-1)*(80+midW1),bH - offsetY)
                    local sp = G_addSp(bkg,pos,str,{anchorCcp = ccp(0.5,0.5),scale = 0.9})
                end
                --组合展示
                local luckyOffestY = -80
                local luckyLayerHeight = 0
                local luckyGroup = self.VoApi:getLuckyGroup()
                for k,v in pairs(luckyGroup) do
                    local titlePic = "ac_ftyx_tf_1.png"
                    if k > 5 then
                        titlePic = "ac_ftyx_tf_2.png"
                    end
                    local luckLayer = CCLayer:create()
                    luckyLayerHeight = 55 + (SizeOfTable(v) * 35)
                    luckyOffestY = luckyOffestY + luckyLayerHeight
                    luckLayer:setContentSize(CCSize(self.dialogWidth - 4,luckyLayerHeight))
                    luckLayer:setPosition(0,bH - luckyOffestY - 316) --306 是量出来的
                    bkg:addChild(luckLayer)
                    local floor = G_addSp(luckLayer,ccp(0,luckyLayerHeight),titlePic,{anchorCcp = ccp(0,1)})
                    local ranStrArr = {getlocal("ac_bbw_rank2"),getlocal("ac_bbw_rank3"),getlocal("ac_bbw_rank4"),getlocal("ac_ftyx_lottery_record_reward_num4"),getlocal("ac_ftyx_lottery_record_reward_num5")}
                    local title = G_addLb(floor, ccp(8,G_getH(floor) / 2),ranStrArr[v[1].showRank],22,{anchorCcp=ccp(0, 0.5)})
                    local lstr = "ac_ftyx_"
                    if self.type and self.type == "jjry" then
                        lstr = "ac_jjry_"
                    end
                    for key, value in pairs(v) do
                        local y 
                        for _k, _v in pairs(value.group) do
                            local x = (_k - 1) * (36 + 3) + 35
                            local str = lstr .. _v ..".png"
                            y = (key - 1) * 35 
                            local sp = G_addSp(luckLayer,ccp(x,luckyLayerHeight - 60 - y),str,{anchorCcp = ccp(0.5,0.5),scale = 0.4})
                        end
                        local divide = v[1].divideRate * 100
                        local tipsStr = getlocal("ac_ftyx_gem_reward_tips",{divide})
                        local tips = G_addWrapLb(luckLayer, ccp(135,luckyLayerHeight - 60 - y),tipsStr,G_getLS(22,18),395,{anchorCcp=ccp(0, 0.5),lbType = "left"})
                    end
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

function acFtyxDrawRewardDialog:dispose()
   
end




