-- 关卡buff预览（敌方或我方）
warTaleLevelBuffSD=newSmallDialog:new()

function warTaleLevelBuffSD:new(buffData)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.buffData = buffData

    return nc
end

function warTaleLevelBuffSD:disposeOther() 

end

function warTaleLevelBuffSD:initContent()
    -- buff数据
    self.message = {}

    local att = self.buffData.att or {} --加成
    local content = self.buffData.tankBuff or {}
    self.tmpTb={}
    self.tmp2Tb = {}
    local totalCellNum = 0
    local tankNameTb = {}

    local buffTb = {} -- 光环
    local attTb = {} -- 属性

    if content and type(content)=="table" then
        for k,v in pairs(content) do
            if v and v[1] then
                local tankId=v[1]
                local id=(tonumber(tankId) or tonumber(RemoveFirstChar(tankId)))
                if id and tankCfg[id] and tankCfg[id].buffShow and tankCfg[id].buffShow[1] then
                    local type=tankCfg[id].buffShow[1]
                    if self.tmpTb[type]==nil then
                        self.tmpTb[type]=tankCfg[id].buffvalue
                        local info = {}
                            info.isTank = true
                            info.tankId = id
                        table.insert(buffTb,info)
                    elseif tankCfg[id].buffvalue > self.tmpTb[type] then
                        self.tmpTb[type]=tankCfg[id].buffvalue
                        self.tmp2Tb[type] = tankCfg[id].buffShow[2]
                    end
                end
            end
        end
        totalCellNum = totalCellNum + SizeOfTable(buffTb)

        if att and type(att)=="table" then
            for key,v in pairs(att) do
                local info = buffEffectCfg[buffKeyMatchCodeCfg[key]]
                local tmp = {}
                tmp.key = info.key
                tmp.name = info.name
                tmp.icon2 = info.icon
                tmp.value = v
                tmp.isTank = false
                table.insert(attTb, tmp)
            end
            totalCellNum = totalCellNum + SizeOfTable(attTb)
        end
    end

    self.message[1] = buffTb
    self.message[2] = attTb

    self.eachCellH = 110
    self.cellH = self:getCellH()

    self:initTv()
end

function warTaleLevelBuffSD:getCellH()
    local cellHeight = 0
    if self.message[1] and #self.message[1] > 0 then
        cellHeight = cellHeight + 40 -- 第一个标题高度
        cellHeight = cellHeight + self.eachCellH * #self.message[1]
    end
    if self.message[2] and #self.message[2] > 0 then
        cellHeight = cellHeight + 40 -- 第二个标题高度
        cellHeight = cellHeight + self.eachCellH * #self.message[2]
    end
    return cellHeight
end

function warTaleLevelBuffSD:initTv()
    local tvY = 20
    local tvH = self.dialogHeight - 50 - tvY
    local function tvCallBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(tvCallBack)
    self.rewardTv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.dialogWidth, tvH),nil)
    self.rewardTv:setPosition(ccp(0,tvY))
    self.rewardTv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.rewardTv:setMaxDisToBottomOrTop(100)
    self.bgLayer:addChild(self.rewardTv)
end

function warTaleLevelBuffSD:eventHandler(handler,fn,idx,cel)
    local fWidth=35
    local iconSize=80
    local bgH = self.eachCellH-5
    local labelSize=G_getLS(20, 18)
    if fn=="numberOfCellsInTableView" then
        return 1
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(self.dialogWidth, self.cellH)
    elseif fn=="tableCellAtIndex" then

        local cell=CCTableViewCell:new()
        cell:autorelease()

        local beginY = self.cellH

        if self.message[1] and #self.message[1] > 0 then
            local titleBg = G_addSp(cell, ccp(self.dialogWidth*0.5, beginY), "warTale_level_buffTitleBg.png", {anchorCcp=ccp(0.5,1)})
            local titleLb = G_addLb(titleBg, getCenterPoint(titleBg), getlocal("warTale_level_buffTitle1"), G_getLS(20,18), {anchorCcp=ccp(0.5,0.5)})
            beginY = beginY - G_getH(titleBg) - 2
            for k, info in pairs(self.message[1]) do
                local buffBg = G_addScale9Sp(cell, ccp(self.dialogWidth/2, beginY), "newUI_bkg9.png", CCRect(9,9,2,2), CCSizeMake(self.dialogWidth-10,bgH), {anchorCcp=ccp(0.5, 1), chilNum=1})

                local tankId,id,type= nil,nil,nil
                tankId = info.tankId
                id=(tonumber(tankId) or tonumber(RemoveFirstChar(tankId)))
                type=tankCfg[id].buffShow[1]
                -- 图标
                local ghPic= "tank_gh_" ..type.. ".png"
                local ghSp = CCSprite:createWithSpriteFrameName(ghPic);
                local iconScale=iconSize/ghSp:getContentSize().width
                ghSp:setAnchorPoint(ccp(0.5,0.5));
                ghSp:setPosition(fWidth+iconSize/2, bgH/2)
                buffBg:addChild(ghSp,2)
                ghSp:setScale(iconScale)
                -- 名字
                local nameStr = getlocal("tank_gh_name_" .. type)
                local ghNameLb=GetTTFLabel(nameStr,labelSize)
                ghNameLb:setAnchorPoint(ccp(0,0.5))
                ghNameLb:setPosition(ccp(ghSp:getPositionX()+iconSize/2+13, G_getLS(bgH-35, bgH-15)))
                buffBg:addChild(ghNameLb)
                -- 等级
                local ghLvLb=GetTTFLabel(getlocal("fightLevel",{self.tmp2Tb[type] or tankCfg[id].buffShow[2]}),labelSize)
                ghLvLb:setAnchorPoint(ccp(0,0.5))
                ghLvLb:setPosition(ccp(ghNameLb:getPositionX()+ghNameLb:getContentSize().width+5, ghNameLb:getPositionY()))
                buffBg:addChild(ghLvLb)
                ghLvLb:setColor(ccc3(101, 227, 254))
                -- 描述
                local value
                local initValue = self.tmpTb[type] or tankCfg[id].buffvalue
                if tonumber(initValue)<1 then
                    value=tonumber(initValue)*100
                else
                    value=tonumber(initValue)
                end
                local desStr=getlocal("tank_gh_des_" .. type,{value})
                local lbY = G_getLS(bgH-60, ghNameLb:getPositionY()-G_getH(ghNameLb)/2-5)
                local ghDesLb=G_addWrapLb(buffBg, ccp(ghNameLb:getPositionX(), lbY), desStr, labelSize, 395, {anchorCcp=ccp(0, 1),lbType="left", childNum=2})

                beginY = beginY - self.eachCellH
            end
        end

        if self.message[2] and #self.message[2] > 0 then
            local titleBg = G_addSp(cell, ccp(self.dialogWidth*0.5, beginY), "warTale_level_buffTitleBg.png", {anchorCcp=ccp(0.5,1)})
            local titleLb = G_addLb(titleBg, getCenterPoint(titleBg), getlocal("warTale_level_buffTitle2"), G_getLS(20,18), {anchorCcp=ccp(0.5,0.5)})
            beginY = beginY - G_getH(titleBg) - 2

            for k, info in pairs(self.message[2]) do
                local attBg = G_addScale9Sp(cell, ccp(self.dialogWidth/2, beginY), "newUI_bkg9.png", CCRect(9,9,2,2), CCSizeMake(self.dialogWidth-10,bgH), {anchorCcp=ccp(0.5, 1), chilNum=1})

                --图标
                local iconSp = G_addSp(attBg, ccp(fWidth+iconSize/2, bgH * 0.5), info.icon2, {anchorCcp = ccp(0.5, 0.5), childNum=2})
                iconSp:setScale(iconSize/G_getW(iconSp))
                if info.icon2 == "buffIcon_firstValue.png" then -- 先手值
                    G_addSp(attBg, ccp(iconSp:getPositionX(), iconSp:getPositionY()), "Icon_BG.png", {anchorCcp = ccp(0.5, 0.5), childNum=1})
                end
                --加成的名字
                local buffNameLb = G_addLb(attBg, ccp(iconSp:getPositionX()+iconSize/2+13, bgH-35), getlocal(info.name), labelSize, {anchorCcp = ccp(0, 0.5)})

                local showStr = nil
                if info.key == "first" then
                    showStr = " +" .. info.value
                else
                    showStr = " +" .. (info.value * 100) .. '%' 
                end
                --加成的值
                G_addLb(attBg, ccp(buffNameLb:getPositionX(), bgH-60), showStr , labelSize, {anchorCcp = ccp(0, 1), fColor = ccc3(101, 227, 254)})

                beginY = beginY - self.eachCellH
            end
        end
        return cell

    elseif fn=="ccTouchBegan" then
        isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        isMoved=true
    elseif fn=="ccTouchEnded"  then

    end
end