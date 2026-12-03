-- 活动组
acBundleDialog = commonDialog:new()

function acBundleDialog:new(bundleKey)
    local nc = {
        
    }
    setmetatable(nc, self)
    self.__index = self
    nc.bundleKey = bundleKey

    nc.data,nc.iconPosTb = acBundleVoApi:getAcDataAndPosTb(bundleKey)

    G_ap("public/acNewUI")
    G_ap("public/acGroupImages/acGroup_enterIcon") -- 入口图标都放在这里了，有新的在这加就行（现在图标尺寸是89*85的那种）
    G_ap("public/acGroupImages/acGroup_iconBg") -- 图标背景 每次都有新的，里面的图能换就直接换了

    -- G_ap("public/acGroupImages/acGroup_2024XN")  --2024新年活动组
    
    return nc;
end

function acBundleDialog:initTableView()
     if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end
    self:initMainContent()
end

function acBundleDialog:initMainContent()

    if self.UIBkg ~= nil then
        self.UIBkg:removeFromParentAndCleanup(true)
        self.UIBkg = nil
    end
    self.UIBkg = CCNode:create()
    self.UIBkg:setPosition(0,0)
    self.bgLayer:addChild(self.UIBkg,2)

    ----------------背景图--------------------
    local bkgStr = "public/acGroupImages/acGroupImages_2024MM.jpg"
    if G_isGermony() then
        bkgStr = "public/acGroupImages/acGroupImages_2024MMDE.jpg"
    end
    if self.bundleKey == "acBundle3" then
        bkgStr = "public/acGroupImages/acGroup_2024LH_mainBG.jpg"
    elseif self.bundleKey == "acBundle4" then
        bkgStr = "public/acGroupImages/acGroup_bundle4_mainBG.jpg"
    end
    local bkg = G_addSp_noPlist(self.UIBkg, bkgStr, ccp(G_SW/2,G_SH-80), {anchorCcp=ccp(0.5,1), childNum=0})
    -- G_addSp_noPlist(self.UIBkg, "public/acWyjz/ac_spingfe22_Banner.jpg", ccp(G_SW/2,G_SH-80), {anchorCcp=ccp(0.5,1)})
    --G_addSp(self.UIBkg, ccp(G_SW/2,0), "ac_3czfl_bottom_bg.png", {anchorCcp=ccp(0.5,0), childNum=1})
    if self.bundleKey == "acBundle3" and G_isGermony() == true then
        G_addSp_noPlist(bkg, "public/acGroupImages/acGroup_2024LH_num.png", ccp(0, G_getH(bkg)), {anchorCcp=ccp(0,1), childNum=1})
    end
    -- G_addSp(self.UIBkg, ccp(G_SW/2, 0), "ac_2022FH_botDecoration.png", {anchorCcp=ccp(0.5, 0)})
    G_addSp_noPlist(self.bgLayer,"public/ac_newBkg.jpg",ccp(0,0),{anchorCcp=ccp(0,0)})
    ----------------背景图--------------------


    ----------------活动入口--------------------
    for k, v in pairs(self.data) do
        local cellData = v
        if cellData.iconPosIdx then
            local acVo = activityVoApi:getActivityVo(cellData.key)
            local voApi = activityVoApi:getVoApiByType(cellData.key)
            local function closeCallFunc()
                self:updateUI()
            end
            local function enterIconFun()
                acBundleVoApi:enterIconFun(cellData,closeCallFunc,acVo,voApi,self.layerNum)
            end

            local lbY=35
            --不同活动入口底图不同时，用下面这段
            -- if cellData.iconPosIdx%3 == 2 then
            --     G_addSp(self.UIBkg,self.iconPosTb[cellData.iconPosIdx],"2022WY_bg2.png",{anchorCcp=ccp(0.5,0.5)})
            --     lbY=15
            -- else
            --     G_addSp(self.UIBkg,self.iconPosTb[cellData.iconPosIdx],"2022WY_bg1.png",{anchorCcp=ccp(0.5,0.5)})
            --     lbY=5
            -- end

            local iconPic = cellData.icon
            if cellData.isBigIcon == true then
                iconPic = cellData.iconBig
            end

            local iconX = self.iconPosTb[cellData.iconPosIdx].x
            local iconY = self.iconPosTb[cellData.iconPosIdx].y + G_is5x(0, 105)

            local enterIcon = G_addSp(self.UIBkg, ccp(iconX, iconY), iconPic, {anchorCcp=ccp(0.5,0.5),layerNum=self.layerNum,touchNum=3,callFun=enterIconFun,childNum=3})
            local acLable
            local rpParent = enterIcon -- 红点的父容器
            if v.showBg == true then -- 图标下面的背景
                if v.iconBgPic == "ac_zhpIconBg_left.png" or v.iconBgPic == "ac_zhp2IconBg_left.png" or v.iconBgPic == "ac_2022GQ_leftBg.png" or v.iconBgPic == "ac_2022GE_leftBg.png" or v.iconBgPic == "ac_2022SD_leftBg.png" or v.iconBgPic == "ac_2022CJ_leftBg.png" or v.iconBgPic == "ac_2023QR_leftBg.png" or v.iconBgPic == "ac_2023CY_leftBg.png" or v.iconBgPic == "ac_2023FH_leftBg.png" or v.iconBgPic == "ac_2023WY_leftBg.png" or v.iconBgPic == "ac_2023XR_leftBg.png" or v.iconBgPic == "ac_2023JJTB_left.png" 
                    or v.iconBgPic == "acGroup_bg_l1.png" or v.iconBgPic == "acGroup_bg_l2.png" or v.iconBgPic == "acGroup_bg_l9.png"
                    or v.iconBgPic == "acGroup_mmIconBg_L.png" or v.iconBgPic == "acGroup_mmDEIconBg_L.png" 
                    then
                                           
                    local iconBg = G_addSp(self.UIBkg, ccp(0, iconY), cellData.iconBgPic, {anchorCcp=ccp(0,0.5),childNum=2,layerNum=self.layerNum,touchNum=3,callFun=enterIconFun})
                    local titleStr = getlocal(cellData.name)
                    if cellData.name_DE and cellData.name_DE ~= "" and G_isGermony() == true then
                        titleStr = getlocal(cellData.name_DE)
                    end
                    acLable = G_addWrapLb(iconBg, ccp(152, G_getH(iconBg)/2), titleStr, G_getLS(20,18), 135,{anchorCcp=ccp(0, 0.5),lbType="left"})
                elseif v.iconBgPic == "ac_zhpIconBg_right.png" or v.iconBgPic == "ac_zhp2IconBg_right.png" or v.iconBgPic == "ac_2022GQ_rightBg.png" or v.iconBgPic == "ac_2022GE_rightBg.png" or v.iconBgPic == "ac_2022SD_rightBg.png" or v.iconBgPic == "ac_2022CJ_rightBg.png" or v.iconBgPic == "ac_2023QR_rightBg.png" or v.iconBgPic == "ac_2023CY_rightBg.png" or v.iconBgPic == "ac_2023FH_rightBg.png" or v.iconBgPic == "ac_2023WY_rightBg.png" or v.iconBgPic == "ac_2023XR_rightBg.png" or v.iconBgPic == "ac_2023JJTB_right.png"
                    or v.iconBgPic == "acGroup_bg_r1.png" or v.iconBgPic == "acGroup_bg_r2.png" or v.iconBgPic == "acGroup_bg_r9.png"
                    or v.iconBgPic == "acGroup_mmIconBg_R.png" or v.iconBgPic == "acGroup_mmDEIconBg_R.png" 
                    then
                    
                    local iconBg = G_addSp(self.UIBkg, ccp(G_SW-5, iconY), cellData.iconBgPic, {anchorCcp=ccp(1,0.5),childNum=2,layerNum=self.layerNum,touchNum=3,callFun=enterIconFun})
                    local titleStr = getlocal(cellData.name)
                    if cellData.name_DE and cellData.name_DE ~= "" and G_isGermony() == true then
                        titleStr = getlocal(cellData.name_DE)
                    end
                    acLable = G_addWrapLb(iconBg, ccp(G_getW(iconBg) - 150, G_getH(iconBg)/2), titleStr, G_getLS(20,18), 135,{anchorCcp=ccp(1, 0.5),lbType="right"})
                elseif v.iconBgPic == "ac_gn7zn_iconBg.png" or v.iconBgPic == "ac_2023FQJ_iconBg.png" or v.iconBgPic == "acGroup_bg_s1.png" then
                    local iconBg = G_addSp(self.UIBkg, self.iconPosTb[cellData.iconPosIdx], cellData.iconBgPic, {anchorCcp=ccp(0.5,0.5),childNum=1,layerNum=self.layerNum,touchNum=3,callFun=enterIconFun})
                    local lbY = 15
                    if v.iconBgPic == "ac_2023FQJ_iconBg.png" then
                        enterIcon:setPositionY(self.iconPosTb[cellData.iconPosIdx].y + 10)
                        lbY = 30
                    elseif v.iconBgPic == "acGroup_bg_s1.png" then
                        enterIcon:setPositionY(self.iconPosTb[cellData.iconPosIdx].y + 18)
                        lbY = 50
                    end
                    acLable = G_addWrapLb(iconBg, ccp(G_getW(iconBg)/2,lbY), getlocal(cellData.name), G_getLS(20,18), 135,{anchorCcp=ccp(0.5, 0.5),lbType="center"})
                elseif v.iconBgPic == "ac_2024XN_text_fl.png" then --2024新年活动组 特殊处理
                    local mw,mh = G_getW(enterIcon)/2,G_getH(enterIcon)/2
                    local textLfArr = {tjlb = ccp(1.5 + mw,-95 + mh),activeShop = ccp(28 + mw,-89 + mh),activeTask = ccp(-9.5+ mw,-100.5 + mh),ylbd = ccp(22.5 + mw,-124 + mh),pfzm = ccp(-9.5+ mw,-100.5 + mh)}
                    local iconBg = G_addSp(enterIcon,textLfArr[cellData.key], cellData.iconBgPic, {callFun=enterIconFun,anchorCcp=ccp(0.5,0.5),childNum=1,layerNum=self.layerNum,touchNum=3})
                    rpParent = iconBg
                    acLable = G_addWrapLb(iconBg, ccp(G_getW(iconBg)/2 - 13,G_getH(iconBg)/2), getlocal(cellData.name), G_getLS(20,18), 135,{isBold = true,anchorCcp=ccp(0.5, 0.5),lbType="center"})
                    if cellData.icon1 then
                        local enterIcon1 = G_addSp(enterIcon, ccp(0,0), cellData.icon1, {anchorCcp=ccp(0,0),layerNum=self.layerNum,childNum=1,callFun=enterIconFun,childNum=2})
                        self:showEffect(enterIcon,v.key,enterIcon1)
                    end
                    if cellData.key == "pfzm" then
                        enterIcon:setVisible(false)
                        G_addMainBuildAnimateForSkin62(self.UIBkg,281, G_SH - (1136 - 855),1.4,3)
                        local ljqw = G_addSp(self.UIBkg, ccp(449,  G_SH - (1136 - 538)), "ac_2024XN_ljqw.png", {callFun=enterIconFun,childNum = 5,anchorCcp=ccp(0.5, 0.5),layerNum=self.layerNum,touchNum=3})
                        local ljqwLb = G_addWrapLb(ljqw, ccp(116,90), getlocal("jumpButton"), G_getLS(24,18), 150,{anchorCcp=ccp(0.5,0.5),lbType="center",fColor = ccc3(0,0,0)})
                        ljqwLb:setRotation(-8.8)
                    end
                end
                -- acLable = G_addWrapLb(enterIcon, ccp(G_getW(enterIcon)/2, lbY), getlocal(cellData.name), G_getLS(22,14), 150,{anchorCcp=ccp(0.5,0.5),lbType="center"})
            else
                acLable = G_addWrapLb(enterIcon, ccp(G_getW(enterIcon)/2, lbY), getlocal(cellData.name), G_getLS(22,14), 150,{anchorCcp=ccp(0.5,0.5),lbType="center"})
                if v.hideName then
                    acLable:setVisible(false)
                end
            end
            if acBundleVoApi:acCanReward(cellData) == true then
                local redPoint = G_addSp(rpParent, ccp(G_getW(rpParent)-15, G_getH(rpParent)-15), "newNumBg.png", {childNum = 5,anchorCcp=ccp(0, 0)})
                if cellData.iconBgPic == "ac_2024XN_text_fl.png" then
                    redPoint:setAnchorPoint(ccp(0.5, 0.5))
                    redPoint:setPosition(ccp(10, G_getH(rpParent)))
                elseif self.bundleKey == "acBundle3" then
                    redPoint:setAnchorPoint(ccp(0.5, 0.5))
                    redPoint:setPosition(ccp(G_getW(rpParent)-15, G_getH(rpParent)-15))
                end
            end
        end
    end
    ----------------活动入口--------------------
end

function acBundleDialog:updateUI()
    if G_checkCanRrefreshAfterRequest(self,ptb) == false then
        return
    end
    self:initMainContent()

end

function acBundleDialog:showEffect(node,key,moveNode)
    local mw,mh = G_getW(node)/2,G_getH(node)/2
    local dzPos = { 
        activeTask = {pos = ccp(-1.5 + mw,12 + mh),delay = 0},
        ylbd = {pos = ccp(5.8 + mw,-16 + mh),delay = 0.4},
        activeShop = {pos = ccp(mw,19.5 + mh),delay = 0.8},
        tjlb ={ pos = ccp(-6 + mw,13 + mh),delay = 1.2},
    }
    G_addOneEff(node, dzPos[key].pos, 10,"ac_2024XN_eff_dzg_", {childNum=3,delay = 0.1,scale=1,blendInfo={GL_SRC_ALPHA,GL_ONE}})
    if key == "ylbd" then
        G_addOneEff(node, ccp(5 + mw,26 + mh), 10,"ac_2024XN_eff_cd", {delay = 0.1,scale=1,blendInfo={GL_SRC_ALPHA,GL_ONE}})
    end
    local delay = CCDelayTime:create(dzPos[key].delay)
    local move1 = CCMoveBy:create(1,ccp(0,5))
    local move2 = CCMoveBy:create(1,ccp(0,-5))
    local acArr = CCArray:create()
    acArr:addObject(delay)
    acArr:addObject(move1)
    acArr:addObject(move2)
    local seq = CCSequence:create(acArr)
    local repeatForever = CCRepeatForever:create(seq)
    moveNode:runAction(repeatForever)
end

function acBundleDialog:dispose()
    local bkgStr = "public/acGroupImages/acGroup_202461_mainBG.jpg"
    if G_isGermony() then
        bkgStr = "public/acGroupImages/acGroup_202461_mainBG.jpg"
    end
    G_rj(bkgStr)

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end

    G_rp("public/acNewUI")
    G_rp("public/acGroupImages/acGroup_enterIcon")
    G_rp("public/acGroupImages/acGroup_iconBg")

    -- G_rp("public/acGroupImages/acGroup_FQJ2023")    

    G_rj("public/ac_newBkg.jpg")
    -- G_rp("public/acGroupImages/acGroup_2024XN")  -- 2024新年活动组
 
    self = nil
end
