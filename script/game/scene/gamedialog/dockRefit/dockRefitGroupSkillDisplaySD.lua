
-- 船坞改造厂 武器技能展示
dockRefitGroupSkillDisplaySD=newSmallDialog:new()

function dockRefitGroupSkillDisplaySD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function dockRefitGroupSkillDisplaySD:initOtherParams(params)
    if params.wKey then
        self.wKey = params.wKey
    end
    if params.showType then
        self.showType = params.showType
    end
    if params.wData then
        self.wData = params.wData
    end

    local cfg = dockRefitVoApi:getGroupSkillCfg(self.wKey)
    self.dialogHeight = 220 + SizeOfTable(cfg or {}) * 120
end

function dockRefitGroupSkillDisplaySD:getGroupSkillFormatCfg()
    local cfg = dockRefitVoApi:getGroupSkillCfg(self.wKey)
    local list = {}
    if cfg then
        for k, v in pairs(cfg) do
            local vo = G_clone(v)
            vo.key = k
            table.insert(list, vo)
        end
        local function sortHandler(a,b)
            local aid = tonumber(string.sub(a.key, 3))
            local bid = tonumber(string.sub(b.key, 3))
            return aid < bid
        end
        table.sort(list, sortHandler)
    end
    return list
end

function dockRefitGroupSkillDisplaySD:initContent()
    
    if G_isNull(self.closeBtn) == false then
        self.closeBtn:removeFromParentAndCleanup(true)
        self.closeBtn = nil
    end

    self.titleLb:setPositionY(self.dialogHeight - 25)

    local cellHeight = 120
    local posY = self.conH - 20

    if self.showType == 2 then
        self.wData = dockRefitVoApi:getWeaponList(self.wKey)
    end
    local wSkillKey = dockRefitVoApi:getWeaponSkillKey(self.wKey)
    local wSkillCfg = dockRefitVoApi:getWeaponSkillCfg(wSkillKey)
    local wSkillIconSp = G_addSp(self.contentBg, ccp(40,posY), dockRefitVoApi:getWeaponSkillPic(wSkillKey), {noTouch=true, anchorCcp=ccp(0, 1), childNum=1})
    local wSkillLv = self.showType == 1 and dockRefitVoApi:getWeaponSkillMaxLv(self.wData) or dockRefitVoApi:getWeaponSkillActiveLv(self.wData)
    G_addWrapLb(self.contentBg, ccp(G_getPx(wSkillIconSp)+G_getW(wSkillIconSp)+20,G_getPy(wSkillIconSp)-G_getH(wSkillIconSp)/2), dockRefitVoApi:getWeaponSkillDesc(wSkillKey,wSkillLv), G_getLS(20,16), self.conW-(G_getPx(wSkillIconSp)+G_getW(wSkillIconSp)+15), {anchorCcp=ccp(0,0.5), childNum=1, lbType="left", lbTypeV="center"})
    G_addLb(wSkillIconSp, ccp(G_getW(wSkillIconSp)/2,0), G_LV()..wSkillLv, 18, {anchorCcp=ccp(0.5,1), childNum=1})

    posY = posY - cellHeight

    local list = self:getGroupSkillFormatCfg()
    local activeGroupSkillKey = dockRefitVoApi:getWeaponActiveGroupSkillKey(self.wKey,self.wData)
    local function getBulletList(group)
        local bRet = {}
        local num = 1
        for k, v in pairs(group) do
            if v > 0 then
                for kk = 1, v, 1 do
                    bRet[num] = k
                    num = num + 1
                end
            end
        end
        return bRet
    end
    for k, v in pairs(list) do

        local gSkillIconSp = G_addSp(self.contentBg, ccp(40,posY), dockRefitVoApi:getWeaponSkillPic(v.key), {noTouch=true, anchorCcp=ccp(0, 1), childNum=1})
        local bulletList = getBulletList(v.group)
        local gunSkillMaxNum = #bulletList
        local gunPosTb = G_getIconSequencePosx(2,13,G_getW(gSkillIconSp)/2,gunSkillMaxNum)
        for gunPos = 1, gunSkillMaxNum, 1 do
            G_addSp(gSkillIconSp, ccp(gunPosTb[gunPos],12), "dockRefit_weaponGunColor_"..bulletList[gunPos]..".png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1})
        end

        local gSkillDescLb = G_addWrapLb(self.contentBg, ccp(G_getPx(gSkillIconSp)+G_getW(gSkillIconSp)+20,G_getPy(gSkillIconSp)-G_getH(gSkillIconSp)/2), dockRefitVoApi:getGroupSkillDesc(self.wKey,v.key), G_getLS(20,16), self.conW-(G_getPx(gSkillIconSp)+G_getW(gSkillIconSp)+20)-20, {anchorCcp=ccp(0,0.5), childNum=1, lbType="left", lbTypeV="center"})

        if G_checkIsSameString(activeGroupSkillKey, v.key) == true then
            gSkillDescLb:setColor(G_ColorEquipGreen)
        end

        posY = posY - cellHeight
    end
end



