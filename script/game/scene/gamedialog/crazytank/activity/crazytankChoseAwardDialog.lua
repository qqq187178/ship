--crazytankChoseAwardDialog
--[[
	功能开启奖励
]]

local crazytankChoseAwardDialog = class("crazytankChoseAwardDialog", smallDialog:new() )

function crazytankChoseAwardDialog:dispose()
    -- G_rp("public/yellowFlicker",1,true)
    -- crazytankVoApi:removeShowedDialog(self)
    self.choseTb = nil
	self = nil
end


function crazytankChoseAwardDialog:ctor(layerNum,info,callback)
    -- crazytankVoApi:addShowedDialog(self)

    -- G_ap("public/yellowFlicker", 1, true)
    self.info = info or {}
    self.callback = callback
    self.isTouch=false
    self.isUseAmi=nil
    self.layerNum = layerNum 

    self.bgSize = CCSizeMake(400, 400)
    local titleStr = getlocal("crazytank_zbChoseBySelf")
    local function closeCallBack()
        crazytankVoApi:setChoseAwardInNewGiftCfg()
        self:close()
    end

    self.bgLayer=G_CreateCrazytank_SmallDialog3(self.bgSize, {titleStr}, handler(self, self.close) , self.layerNum,{addBlackBg = true})
    -- self.bgLayer:setContentSize(self.bgSize)
    self.dialogLayer=CCLayer:create()

    self.bgWidth = self.bgLayer:getContentSize().width
    self.bgHeight = self.bgLayer:getContentSize().height
    self:show()

    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true);

    sceneGame:addChild(self.dialogLayer,self.layerNum)

    self:addChoseBtn()
    self:addAwardListShow()
    self:addForbidSp()
end

function crazytankChoseAwardDialog:addAwardListShow()

    local selectSp = G_addScale9Sp2(self.bgLayer, ccp(10000, 10000), "crazytank_tankselectbg.png", CCRect(30, 30, 2, 2), CCSizeMake(100, 100), {anchorCcp = Anchor.MiddleCenter})

    local choseAwardTb = self.info.choseAwardTb or {}
    local fmtAwardTb = crazytankVoApi:FormatItem(choseAwardTb)

    local iconNum = SizeOfTable(fmtAwardTb)
    local cellCount = math.ceil(iconNum / 3)
    local width = self.bgWidth--G_getW(rewardBg)
    local itemSpace = 10
    local isize = 100
    local firstPosX = G_getCenterSx(width, isize, 3, itemSpace)

    local sy = self.bgHeight * 0.82--G_getH(rewardBg) * 0.5
    local flickTb = self.info.fl or {} 
    self.choseIdx = 0
    for m=1,cellCount do
        for n=1,3 do
            local i = (m - 1) * 3 + n
            local award = fmtAwardTb[i]
            local icon,iconScale
            local iconPos = ccp(firstPosX + (n - 1) * (isize + itemSpace), sy - 50)
            local icon = G_getItemIcon2(award, isize, true, self.layerNum, function ( ... )

                if self.choseIdx ~= i then
                    self.choseIdx = i
                    G_setP(selectSp, iconPos)
                    crazytankVoApi:setChoseAwardInNewGiftCfg(award)
                    do return end
                end

                if award.type == "ce" then
                    local eqlsit1 = crazytankVoApi:getCfg().eqlsit1
                    local eAttributes = G_clone(eqlsit1[award.key])
                    local lv = eAttributes.lv
                    local ra =  eAttributes.ra
                          eAttributes.lv = nil
                          eAttributes.ra = nil
                    local equip = crazytankVoApi:formatAEquip(award.key, lv, ra, eAttributes)

                    local crazytankSmallDialog = G_requireLua("game/scene/gamedialog/crazytank/crazytankSmallDialog")
                    crazytankSmallDialog:showEquipAttributesDetailDialog(equip, self.layerNum + 1, true)
                else
                    return true--G_showNewPropInfo(self.layerNum + 1, true, true, nil, award, nil, nil, nil, nil, true)
                end
            end, {isNumShow = false, priority = -(self.layerNum - 1) * 20 - 4})
            icon:setTouchPriority(-(self.layerNum-1) * 20 - 2)
            icon:setAnchorPoint(ccp(0.5, 0.5))
            icon:setPosition(iconPos)

            local numLb=GetTTFLabel("x"..FormatNumber(award.num),20)
            numLb:setAnchorPoint(ccp(1,0))
            numLb:setPosition( G_getW(icon) - 6, 6)
            self.bgLayer:addChild(icon)


            if award.type == "ce" then
                local level = crazytankVoApi:getCfg().eqlsit1[award.key].lv
                numLb:setString(getlocal("fightLevel", {level}))
            end

            icon:addChild(numLb,4)


            local numBg=LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function ()end)
            numBg:setAnchorPoint(ccp(1,0))
            numBg:setContentSize(CCSizeMake(numLb:getContentSize().width*numLb:getScale()+5,numLb:getContentSize().height*numLb:getScale()-3))
            numBg:setPosition(ccp(icon:getContentSize().width-5,5))
            numBg:setOpacity(150)
            icon:addChild(numBg,3)

            local iconLb = G_addLb(icon,ccp(50,-2),getlocal("crazytank_choseGift_idx"..i),G_getLS(17,14),{anchorCcp=ccp(0.5,1)})

        end
        sy = sy - 120
    end
end

function crazytankChoseAwardDialog:addChoseBtn( )
    local fumoBtn, fumoMenu = G_createBotton(self.bgLayer, ccp(self.bgWidth * 0.5, 45), {getlocal("dailyAnswer_tab1_btn"), G_getLS(22, 20), G_ColorBlack}, "crazytank_newBtn2.png", "crazytank_newBtn2.png", "crazytank_newBtn2.png", function (...)
        local tabIndex,awardIndex = crazytankVoApi:getNewJoinSelectTabIndex( ),crazytankVoApi:getChoseAwardInNewGiftCfg().index
        -- print("tabIndex---->>>>",tabIndex, awardIndex)
        if not tabIndex or not awardIndex then
            G_showTipsDialog(getlocal("crazytank_zbChoseBySelfErrorTip1"))
            do return end
        end

        local function overHandl( )
            if self.callback then
                self.callback()
            end
            self:close()
        end
        crazytankVoApi:socketSaveChoseAwardIndex(tabIndex,awardIndex,overHandl)

    end, 0.8, -(self.layerNum - 1) * 20 - 4, nil, nil, ccp(0.5, 0.5))
end


function crazytankChoseAwardDialog:addForbidSp()
	G_addScale9Sp2(self.bgLayer,ccp(self.bgSize.width * 0.5,self.bgSize.height),"BlackBg.png",CCRect(2,2,2,2),self.bgSize,{layerNum = self.layerNum,anchorCcp=ccp(0.5,0), opacity = 0,callFun=function()
		self:close()
	end})
	G_addScale9Sp2(self.bgLayer,ccp(self.bgSize.width * 0.5,0),"BlackBg.png",CCRect(2,2,2,2),self.bgSize,{layerNum = self.layerNum,anchorCcp=ccp(0.5,1), opacity = 0,callFun=function()
		self:close()
	end})
end

return crazytankChoseAwardDialog