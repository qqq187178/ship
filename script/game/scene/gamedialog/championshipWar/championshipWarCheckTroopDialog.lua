--军团锦标赛查看军团成员出战派兵情况
championshipWarCheckTroopDialog = smallDialog:new()

function championshipWarCheckTroopDialog:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    self.type = 1004
    return nc
end

function championshipWarCheckTroopDialog:showTroopDialog(troopsInfo, titleStr, layerNum)
    local sd = championshipWarCheckTroopDialog:new()
    sd:initTroopDialog(troopsInfo, titleStr, layerNum)
end

function championshipWarCheckTroopDialog:initTroopDialog(troopsInfo, titleStr, layerNum)
    self.isTouch = false
    self.isUseAmi = true
    self.layerNum = layerNum
    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setBSwallowsTouches(true)
    
    local function close()
        self:close()
    end
    self.bgSize = CCSizeMake(616, 750)
    local dialogBg = G_getNewDialogBg(self.bgSize, titleStr, 28, nil, layerNum, true, close)
    self.bgLayer = dialogBg
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer, 2)
    self.dialogLayer:setTouchPriority(-(layerNum - 1) * 20 - 1)

    --展示部队派兵情况需要的格式就是将领id集合  以及相对应的等级和品质集合
    local hero = {}--将领id集合
    local heroList = {}--将领等级和品质集合
    if troopsInfo and troopsInfo.hero then
        for k,v in pairs(troopsInfo.hero) do
            if v and v ~= "" and v ~= 0 then
                local hidArr = Split(v,"-")
                if hidArr and hidArr[1] then
                    local hid = hidArr[1]
                    hero[k] = hid
                    heroList[hid] = {tonumber(hidArr[2]),tonumber(hidArr[3])}
                end
            else
                hero[k] = 0
            end
        end
        heroVoApi:setHeroListForDisplay(self.type, heroList)
    end

    G_addSelectTankLayer(self.type,self.bgLayer,layerNum,nil,nil,nil,true,self.bgSize.height-70)
    if troopsInfo and troopsInfo.tank then
        G_updateSelectTankLayer(self.type,self.bgLayer,layerNum,1,troopsInfo.tank,hero,troopsInfo.equip,troopsInfo.plane,troopsInfo.sequipSkill,troopsInfo.at,troopsInfo.airShipId)
    end
    self:show()
    
    --确定
    local btnScale, priority = 0.8, -(layerNum - 1) * 20 - 4
    G_createBotton(dialogBg, ccp(self.bgSize.width / 2, 60), {getlocal("ok")}, "BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png", close, btnScale, priority)
    
    local function touchLuaSpr()
        
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), touchLuaSpr)
    touchDialogBg:setTouchPriority(-(layerNum - 1) * 20 - 1)
    local rect = CCSizeMake(640, G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(250)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg, 1)
    
    sceneGame:addChild(self.dialogLayer, layerNum)
    self.dialogLayer:setPosition(ccp(0, 0))
end

function championshipWarCheckTroopDialog:dispose()
    heroVoApi:setHeroListForDisplay(self.type, nil)
    if G_editLayer[self.type] and G_editLayer[self.type].dispose then
        G_editLayer[self.type]:dispose()
    end
    self.type = nil
    self.bgSize = nil
    self = nil
end
