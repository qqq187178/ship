
-- 灭世机甲 cpu核心的详情小面板
mechaCpuCoreSD=newSmallDialog:new()

function mechaCpuCoreSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    G_ap("public/mecha/mechaImage_cpu")
    return nc
end

function mechaCpuCoreSD:dispose()
    G_rp("public/mecha/mechaImage_cpu")
    if self.bgLayer and tolua.cast(self.bgLayer, "LuaCCScale9Sprite") then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil
end

function mechaCpuCoreSD:initOtherParams(params)
    if params.planId then
        self.planId = params.planId
    end
    if params.cpuId then
        self.cpuId = params.cpuId
    end
    if params.operateCallBack then
        self.operateCallBack = params.operateCallBack
    end
    if params.bkg then
        self.bkg = params.bkg
    end
    
    if params.bkgRect then
        self.bkgRect = params.bkgRect
    end

    self.titleStr = ""
end

function mechaCpuCoreSD:initContent()

    if G_isNull(self.closeBtn) == false then
        self.closeBtn:removeFromParentAndCleanup(true)
        self.closeBtn = nil
    end

    self.contentBg:setContentSize(CCSize(self.dialogWidth - 4,self.dialogHeight))
    self.contentBg:setPosition(ccp(self.dialogWidth / 2, self.dialogHeight))
    self.conW=G_getW(self.contentBg)
    self.conH=G_getH(self.contentBg)

    local iconBgSp = G_addSp(self.contentBg, ccp(75, self.conH - 70), "mecha_cpuIconBg.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
    
    local iconSp = mechaVoApi:getCpuSp(self.cpuId)
    iconSp:setPosition(G_getPx(iconBgSp), G_getPy(iconBgSp))
    iconSp:setScale(80/G_getH(iconSp))
    self.contentBg:addChild(iconSp,2)

    local nameLb = G_addWrapLb(self.contentBg, ccp(G_getPx(iconBgSp)+G_getW(iconBgSp)/2+20, G_getPy(iconBgSp)+G_getH(iconBgSp)/2), mechaVoApi:getCpuName(self.cpuId), G_getLS(22,18), 275,{fColor=G_newGoldColor,anchorCcp=ccp(0,1),lbType="left",lbTypeV="top",childNum=3})
    local powerLb = G_addWrapLb(self.contentBg, ccp(G_getPx(nameLb), G_getPy(nameLb)-G_getH(nameLb)-10), getlocal("alliance_boss_degree",{mechaVoApi:getCpuCorePower(self.cpuId)}), G_getLS(20,16), 275,{anchorCcp=ccp(0,1),lbType="left",lbTypeV="top",childNum=3})
    local titleBgSp = G_addSp(self.contentBg, ccp(8, G_getPy(iconBgSp)-G_getH(iconBgSp)/2-20), "newUI_taskTitleBg.png", {noTouch=true, anchorCcp=ccp(0,1), childNum=3})
    G_addLb(titleBgSp, ccp(15,G_getH(titleBgSp)/2), getlocal("plane_skill_desc_title"), G_getLS(22,18), {fColor=ccc3(174,228,255),childNum=1,anchorCcp=ccp(0,0.5)})
    
    local posY = G_getPy(titleBgSp)-G_getH(titleBgSp)-20
    local skillDescBg = G_addScale9Sp(self.contentBg, ccp(self.conW/2,posY), "newUI_bkg9.png", CCRect(9, 9, 1, 1), CCSizeMake(self.conW-12, posY-80), {anchorCcp=ccp(0.5,1), childNum=3})  
    local skillDescLb = G_addWrapLb(skillDescBg, ccp(G_getW(skillDescBg)/2,G_getH(skillDescBg)-20), mechaVoApi:getCpuDesc(self.cpuId), G_getLS(20,16), G_getW(skillDescBg)-50,{anchorCcp=ccp(0.5,1),lbType="left",lbTypeV="top"})

    if self.planId ~= nil then
        local planCpuId = mechaVoApi:getCpuIdByPlanId(self.planId)

        if planCpuId == self.cpuId then
            G_addWrapLb(self.contentBg, ccp(G_getPx(nameLb), G_getPy(powerLb)-G_getH(powerLb)-10), getlocal("heroMiniSter_lb42"), G_getLS(22,18), 200,{fColor=ccc3(206,149,43),anchorCcp=ccp(0,1),lbType="left",lbTypeV="top"})
            do return end
        end

        local function clickHandler()
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            local function requestCallBack()
                local cb = self.operateCallBack
                if cb then
                    cb(5)
                end
                self:close()
            end
            
            local function confirm()
                mechaVoApi:requestEquipCpu(requestCallBack,self.planId,self.cpuId)
            end
            if planCpuId ~= nil then
                smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),confirm,getlocal("dialog_title_prompt"),getlocal("mecha_cpu_prompt2"),nil,self.layerNum+1)
            else
                confirm()
            end
        end
        G_addBtn(self.contentBg, self.layerNum, ccp(self.conW*0.5, 40), getlocal("accessory_ware"), "newUI_btn5.png","newUI_btn5.png", clickHandler, {anchorCcp=ccp(0.5,0.5)})
    end
end


