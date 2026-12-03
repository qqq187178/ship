-- 活动奇妙南瓜夜 boss伤害与击杀奖励
acQmngyshowRewardDialog=newSmallDialog:new()

function acQmngyshowRewardDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    G_ap("public/acXymm/acXymmImage")

    return nc
end

function acQmngyshowRewardDialog:disposeOther()
    G_rp("public/acXymm/acXymmImage")
end

-- 同步其它参数 重写此方法就行
function acQmngyshowRewardDialog:initOtherParams(params)
    if params and params.operateCb then
        self.operateCb = params.operateCb
    end
end

function acQmngyshowRewardDialog:initContent()
    self.bgSize = CCSizeMake(self.dialogWidth, self.dialogHeight)

    self.rwdLayer = G_addLayer(self.bgLayer)

    self:initDmgRwdInfo()
    self:initKillRwdInfo()
end

function acQmngyshowRewardDialog:initDmgRwdInfo()

    if G_isNull(self.rwdLayer) == true then
        do return end
    end

    if G_isNull(self.dmgRwdLayer) == false then
        self.dmgRwdLayer:removeFromParentAndCleanup(true)
        self.dmgRwdLayer = nil
    end

    self.dmgRwdLayer = G_addLayer(self.rwdLayer)

    local cellBg = G_addScale9Sp(self.dmgRwdLayer, ccp(self.dialogWidth/2, self.dialogHeight - 55), "newUI_bkg6.png", CCRect(14,14,1,1), CCSizeMake(540, 195), {anchorCcp=ccp(0.5, 1)})
    
    local titleBgSp = G_addSp(cellBg, ccp(G_getW(cellBg)/2, G_getH(cellBg)), "newUI_titleBkg3.png", {anchorCcp=ccp(0.5, 1), childNum=1})

    G_addWrapLb(titleBgSp, ccp(G_getW(titleBgSp)/2, G_getH(titleBgSp)/2), acQmngyVoApi:getVersionLocal("ac_qmngy_dmgRwdTitle"), G_getLS(22,18), 210, {anchorCcp=ccp(0.5, 0.5), lbType="center", lbTypeV="center", isBold=true})

    G_addWrapLb(cellBg, ccp(G_getW(cellBg)/2+20, G_getH(cellBg)-63), acQmngyVoApi:getVersionLocal("ac_qmngy_dmgSum"), G_getLS(20,16), 290, {anchorCcp=ccp(1, 0.5), lbType="right", lbTypeV="center",})

    local cur, need = acQmngyVoApi:getBossDmgSchedule()
    local completeFlag = acQmngyVoApi:checkBossDmgRwdIsComplete()
    local scheduleLb = G_addLb(cellBg, ccp(G_getW(cellBg)/2+35, G_getH(cellBg)-63), getlocal("ac_redbagback_lb3",{cur,need}), G_getLS(20,16), {anchorCcp=ccp(0, 0.5), lbType="left", lbTypeV="center",})
    
    if cur < need then
        scheduleLb:setColor(G_ColorRedFlower)
    else
        if completeFlag == false then
            scheduleLb:setColor(G_ColorEquipGreen)
        end
    end

    -- 任务奖励展示
    local rewardCfg = acQmngyVoApi:getBossDmgRwd()
    local rewrdInfo = FormatItem(rewardCfg, nil, true)
    local iconSize = 80
    local iconInterval = 10
    local rewardIconY = 55
    local iconBeginX = 10
    for k, v in pairs(rewrdInfo) do
        G_addItem(cellBg, self.layerNum, ccp(iconBeginX + (k-1)*(iconSize + iconInterval), rewardIconY), iconSize, v, {anchorCcp=ccp(0,0.5),touchNum=3,childNum=2,isShowNum=true})
    end 

    -- 领取按钮
    local function getFunc()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        if completeFlag == true then
            do return end
        end

        if cur >= need then
            local function rCallBack()
                self:initDmgRwdInfo()
                if self.operateCb then
                    self.operateCb()
                end
            end
            acQmngyVoApi:requestDmgReward(rCallBack)
        end
    end
    local btnStr = getlocal("daily_scene_get")
    local btnPic = "newUI_btn6.png"
    local btnEnabled = false
    if completeFlag == true then
        btnStr = getlocal("activity_jinjiezhuangbei_2")
    elseif cur >= need then
        btnEnabled = true
    end
    local btnGet = G_addBtn(cellBg, self.layerNum, ccp(0,0), btnStr, btnPic, btnPic, getFunc, {anchorCcp=ccp(0.5, 0.5), childNum=4, touchNum=4,fsize = G_getLS(20,16)/0.85, scale=0.85})
    btnGet:setPosition(G_getW(cellBg)-75, rewardIconY)
        
    btnGet:setEnabled(btnEnabled)
end

function acQmngyshowRewardDialog:initKillRwdInfo()

    if G_isNull(self.rwdLayer) == true then
        do return end
    end

    local cellBg = G_addScale9Sp(self.rwdLayer, ccp(self.dialogWidth/2, 25), "newUI_bkg6.png", CCRect(14,14,1,1), CCSizeMake(540, 195), {anchorCcp=ccp(0.5, 0)})

    local titleBgSp = G_addSp(cellBg, ccp(G_getW(cellBg)/2, G_getH(cellBg)), "acXymm_titleBg.png", {anchorCcp=ccp(0.5, 1), childNum=1})

    G_addWrapLb(titleBgSp, ccp(G_getW(titleBgSp)/2, G_getH(titleBgSp)/2), acQmngyVoApi:getVersionLocal("ac_qmngy_killRwdTitle"), G_getLS(22,18), 210, {anchorCcp=ccp(0.5, 0.5), lbType="center", lbTypeV="center", isBold=true})

    G_addWrapLb(cellBg, ccp(G_getW(cellBg)/2, G_getH(cellBg)-63), acQmngyVoApi:getVersionLocal("ac_qmngy_bossKillRwdDesc"), G_getLS(20,16), G_getW(cellBg)-30, {anchorCcp=ccp(0.5, 0.5), lbType="center", lbTypeV="center", fColor=G_ColorYellowPro2})

    local rewardCfg = acQmngyVoApi:getAcCfg("bossR")
    local rewrdInfo = FormatItem(rewardCfg, nil, true)
    local iconSize = 80
    local posXTb = G_getIconSequencePosx(2,iconSize+10,G_getW(cellBg)/2,#rewrdInfo)
    for k, v in pairs(rewrdInfo) do
        G_addItem(cellBg, self.layerNum, ccp(posXTb[k], 55), iconSize, v, {anchorCcp=ccp(0.5,0.5),touchNum=3,childNum=2,isShowNum=true})
    end 
end
