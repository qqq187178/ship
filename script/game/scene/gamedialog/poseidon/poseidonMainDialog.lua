
poseidonMainDialog=commonDialog:new()

function poseidonMainDialog:new(layerNum,openType)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.layerNum=layerNum
    self.openType = openType  --是否直接打开部署生产会
    self.releaseArr = {}
    self.equipNodeArr = {}
    --新增
    G_ap("public/poseidon/poseidonImage")
    G_ap("public/poseidon/poseidonBigImage")
    return nc
end

function poseidonMainDialog:initTableView()
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end

    self.bkg = G_addSp_noPlist(self.bgLayer, "public/poseidon/pdn_main_bg2.jpg", ccp(G_SW / 2,G_SH-79), {anchorCcp=ccp(0.5,1)})
    self:showEffEct()
    self.hsIcon = G_addSp_noPlist(self.bgLayer, "public/poseidon/poseidon_icon.png", ccp(G_SW / 2,G_SH-79), {anchorCcp=ccp(0.5,1)})

    local zl_bg = G_addSp(self.bgLayer,ccp(G_SW / 2,G_SH - 98),"pdn_equip_zld.png",{anchorCcp=ccp(0.5,1)})
    local zl_icon = G_addSp(zl_bg,ccp(46,5),"pdn_zl_icon.png",{anchorCcp=ccp(0,0)})
    self.zl_lb = G_addLb(zl_bg,ccp(G_getCx(zl_bg) + 18,G_getCy(zl_bg)),poseidonVoApi:getPower(),22,{anchorCcp=ccp(0.5,0.5)})

    --抽奖记录
    local function shareFunc()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local function callback(fn,data)
            -- local ret,sData = base:checkServerData(data)
            -- if ret == true then
            --     if sData.data then
            --         if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"})== true then
            --             require "luascript/script/game/scene/gamedialog/activityAndNote/acQbqqLogSD"
            --             local td=acQbqqLogSD:new()
            --             local params = {layerNum=self.layerNum + 1, parent=self, titleStr=getlocal("ac_lpbx_record_title"), width=530, height=650, logList=sData.data.log}
            --             td:init(params)
            --         end
            --     end
            -- end
        end
        -- socketHelper:qbqq_getlog(callback)
    end
    -- local shareBtn = G_addBtn(self.bgLayer,self.layerNum, ccp(G_SW- 14, G_SH- 99),"","pdn_share_btn.png","pdn_share_btn.png",shareFunc,{anchorCcp=ccp(1,1),childNum = 2})
    self:initEquipList()

    local function dialogListener(event,data)
        if G_checkCanRrefreshAfterRequest(self) then
            if data.type == "upgrade" then     --转移
                self:refreshEquipLv(data.pos)
            elseif data.type == "advance" then  --装备
                self:setPoseidonEquipImg(data.pos)
            elseif data.type == "lottery" then  --抽奖红点
                self:refreshBoxRed()
            end
            self:refreshPower()
        end
    end
    self.dialogListener=dialogListener
    eventDispatcher:addEventListener("poseidon.message",self.dialogListener)

    if poseidonVoApi:isFirst() and not otherGuideMgr:checkGuide(225) then
        if self.equipNodeArr and self.equipNodeArr[1] and self.equipNodeArr[1].icon then
            otherGuideMgr:setGuideStepField(225,self.equipNodeArr[1].icon,true)
            otherGuideMgr:showGuide(225)
        end
    end

    local boxTouch = function()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        local callback = function()
            
        end
        poseidonVoApi:showLotterSD(self.layerNum + 1,callback)
    end
    local oy = G_isIPad(100,300)
    local boxSp = G_addSp(self.bgLayer,ccp(G_SW - 2,oy),"pdn_lottery_box1.png",{layerNum=self.layerNum, touchNum=2, callFun=boxTouch,anchorCcp=ccp(1,0)})
    self.boxSp = boxSp
    self:refreshBoxRed()

    local tb = {anchorCcp = ccp(1, 0.5)}
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW - 15, G_SH-140), 6, "poseidon_info_",tb)
end

function poseidonMainDialog:initEquipList()
    local equipBack = function(t1,t2,tag)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        poseidonVoApi:showEquipDialog(self.layerNum,tag)
    end

    local posArr = {
        ccp(417,553),ccp(441,454),ccp(454,355),ccp(443,256),ccp(418,157)
    }
    local skillAssociation = poseidonVoApi:getPoseidonCfgByKey("skillAssociation")
    local eqbg = G_addSp(self.bgLayer,ccp(G_SW / 2,G_SH - 94),"pdn_equip_kh.png",{anchorCcp=ccp(0.5,1)})
    for k, v in pairs(posArr) do
        local elv = 0
        local data = poseidonVoApi:getpdnEquipDataByPos(k)
        local eicon = G_addSp(eqbg,v,"pdn_equip_pos" .. k .. ".png",{tag = k,layerNum = self.layerNum,callFun = equipBack,anchorCcp=ccp(0.5,0.5)})
        local elb = G_addLb(eicon,ccp(107,45),"",22)
        self.equipNodeArr[k] = {lv = elb,icon = eicon}
        self:refreshEquipLv(k)
        self:setPoseidonEquipImg(k)
    end
end

function poseidonMainDialog:refreshEquipLv(pos)
    if self.equipNodeArr[pos] then
        local elv = 0
        local data = poseidonVoApi:getpdnEquipDataByPos(pos)
        if data then
            elv = data[2]
        end
        poseidonVoApi:setEquipLvBuyPos(pos,elv)
        self.equipNodeArr[pos].lv:setString("LV.".. elv)
    end
end

function poseidonMainDialog:refreshBoxRed()
    if self.boxSp then
        local rnum = poseidonVoApi:getCanRewardNum()
        if rnum > 0 then
            G_addRedPointSp(self.boxSp,ccp(90,90))
        else
            G_removeRedPointSp(self.boxSp)
        end
    end
end

function poseidonMainDialog:refreshPower(pos)
    if self.zl_lb then
        self.zl_lb:setString(poseidonVoApi:getPower())
    end
end

function poseidonMainDialog:setPoseidonEquipImg(pos)
    local quality = 0
    local data = poseidonVoApi:getpdnEquipDataByPos(pos)
    if data then
        if data[3] > 0  then 
            quality = data[3]
        end
    end
    if quality == 0 then
        return
    end
    local img = poseidonVoApi:getpdnBigImage(pos,quality)
    if img then
        if self.equipNodeArr[pos] and self.equipNodeArr[pos].eqBigSp then
            G_changeSprite(self.equipNodeArr[pos].eqBigSp,img)
        else
            local big = G_addSp(self.bgLayer, ccp(G_SW / 2,G_SH-79),img,{anchorCcp=ccp(0.5,1)})
            self.equipNodeArr[pos].eqBigSp = big
        end
    end
end

function poseidonMainDialog:showEffEct()
    local starPositions = {
        ccp(305, 205),
        ccp(311, 292),
        ccp(265, 412),
        ccp(400, 350),
        ccp(268, 308),
        ccp(489, 102),
        ccp(515, 283),
        ccp(383, 247),
        ccp(615, 523)
    }
    for k, v in pairs(starPositions) do
        local star = G_addSp(self.bgLayer, ccp(v.x,G_SH-v.y),"pdn_main_eff_xx.png",{childNum = 0,opacity = 0,scale = 0,anchorCcp=ccp(0.5,0.5)})
        -- 组合动画
        local delay1=CCDelayTime:create((k-1)*0.4) -- 间隔启动
        local show=CCCallFunc:create(function() star:setVisible(true) end)
        
        -- 第一阶段：0-3秒 放大+显示
        local scaleTo1=CCScaleTo:create(3,1)
        local fadeTo1=CCFadeTo:create(3,255)
        local spawn1=CCSpawn:createWithTwoActions(scaleTo1,fadeTo1)
        
        -- 第二阶段：3-6秒 缩小+隐藏
        local scaleTo2=CCScaleTo:create(3,0)
        local fadeTo2=CCFadeTo:create(3,0)
        local spawn2=CCSpawn:createWithTwoActions(scaleTo2,fadeTo2)
        
        -- 完整动画序列
        local seq=G_getActionSequence({
            delay1,
            CCEaseInOut:create(spawn1,2), 
            CCEaseInOut:create(spawn2,2),
            -- CCDelayTime:create(0.5) -- 循环间隔
        })
        
        star:runAction(CCRepeatForever:create(seq))
    end
    --流星动画 0-6秒 从pos 到epos
    --流星动画间隔0.5秒播放
    local lxPositions = {
        {pos = ccp(610, 40),epos = ccp(-200, 510),scale = 0.5},
        {pos = ccp(560, 30),epos = ccp(-250, 500),scale = 0.65},
        {pos = ccp(640, 60),epos = ccp(-320, 615),scale = 0.8},
        {pos = ccp(660, 150),epos = ccp(-280, 695),scale = 0.9},
        {pos = ccp(660, 100),epos = ccp(-300, 655),scale = 1},
    }
    for k, v in pairs(lxPositions) do
        local lx = G_addSp(self.bgLayer, ccp(v.pos.x,G_SH - v.pos.y),"pdn_main_eff_lx.png",{childNum = 0,scale = v.scale,anchorCcp=ccp(50 / 400 ,75 / 150)})
        lx:setVisible(false)
        lx:setRotation(-30)
        -- 简化后的纯位移动画
        local delay1=CCDelayTime:create((k-1)*0.5) -- 间隔启动
        local show=CCCallFunc:create(function() lx:setVisible(true) end)
        local move=CCMoveTo:create(6, ccp(v.epos.x, G_SH - v.epos.y))
        local resetPos=CCCallFunc:create(function()
            lx:setPosition(ccp(v.pos.x, G_SH - v.pos.y)) -- 重置位置
            lx:setVisible(false)
        end)
        local delay2=CCDelayTime:create(3.2) -- 间隔启动
        local seq=G_getActionSequence({delay1,show,move, resetPos,delay2})
        lx:runAction(CCRepeatForever:create(seq))
    end
end

function poseidonMainDialog:dispose()
    G_rp("public/poseidon/poseidonImage")
    G_rp("public/poseidon/poseidonBigImage")
    G_rj("public/poseidon/pdn_main_bg2.jpg")
    G_rj("public/poseidon/pdn_icon1.png")
    -- for k,v in pairs(self.releaseArr) do
    --     G_rj(v)
    -- end
    self.equipNodeArr= nil
    self.releaseArr = nil
    eventDispatcher:removeEventListener("poseidon.message",self.dialogListener)
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self=nil
end




