--[[
	宝箱的奖励预览
]]

local boxPreview = class("boxPreview", smallDialog:new())

function boxPreview:ctor(layerNum, titleStr,titleSize, rewardList )
    self.isTouch=false
    self.isUseAmi=nil
    self.layerNum = layerNum

    local size = CCSizeMake(500,260)
    local iconSize = 100
    local listSize = SizeOfTable(rewardList)
    if listSize>3 then
        size.height = 250 + math.floor(listSize/3)*(iconSize + 20)
    end

    local function closeCallBack()
        self:close()
    end
    local dialogBg,titleBg,titleLb,closeBtnItem,closeBtn = G_getNewDialogBg(size,titleStr,titleSize,nil,self.layerNum,true,closeCallBack,nil)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
    self.bgSize=CCSizeMake(size.width,size.height)
    self.bgLayer:setContentSize(self.bgSize)
    self:show()

    local function touchLuaSpr()
        -- self:close()
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr)
    touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)

    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true);

    local title2=GetTTFLabelWrap(titleStr2,22,CCSize(self.bgSize.width-60,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    title2:setAnchorPoint(ccp(0,1))
    title2:setPosition(30,self.bgSize.height-80)
    self.bgLayer:addChild(title2)


    local _posY=self.bgSize.height-150
        
    local iconPosX= {self.bgSize.width/2-150,self.bgSize.width/2,self.bgSize.width/2+150}
    if listSize>3 then
        listSize=3
    end
    local _xIndex=1
    for k,v in pairs(rewardList) do
    	local pos = ccp(iconPosX[_xIndex],_posY)
    	if v.isBuff then --这是个buff
            local buffSp = G_addSp(self.bgLayer, pos, v.pic, {anchorCcp = ccp(0.5,0.5), layerNum = self.layerNum, callFun = function()

            end } )
            buffSp:setScale( G_getW(buffSp)/iconSize )

            --等级
            local lvStr = getlocal("uper_level") .. v.lv
            G_addLb(buffSp, ccp(G_getW(buffSp), 1), lvStr, 23, {anchorCcp = ccp(1, 0)})
            --描述
            G_addLb(buffSp, ccp(G_getW(buffSp) * 0.5, 0), v.desc, 23, {anchorCcp = ccp(0.5, 1)})
    	
        elseif v.isZk then --折扣券
            local bgSp = G_addSp(self.bgLayer, pos,"Icon_BG.png", {anchorCcp = ccp(0.5,0.5)} )
            local scale =  iconSize/G_getW(bgSp)
            bgSp:setScale( scale)

            local buffSp = G_addSp(self.bgLayer, pos, v.icon, {anchorCcp = ccp(0.5,0.5), layerNum = self.layerNum, callFun = function()
                G_showNewPropInfo(self.layerNum+1,true,true,nil,v)
            end } )
            
            buffSp:setScale(G_getW(buffSp)/iconSize - 0.05 )

            local numLb=GetTTFLabel("x"..FormatNumber(v.num),23)
            numLb:setAnchorPoint(ccp(1,0))
            numLb:setScale(1/scale)
            numLb:setPosition(ccp(bgSp:getContentSize().width-5,2))
            bgSp:addChild(numLb,4)
            local numBg=LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function ()end)
            numBg:setAnchorPoint(ccp(1,0))
            numBg:setContentSize(CCSizeMake(numLb:getContentSize().width*numLb:getScale()+5,numLb:getContentSize().height*numLb:getScale()-5))
            numBg:setPosition(ccp(bgSp:getContentSize().width-5,5))
            numBg:setOpacity(150)
            bgSp:addChild(numBg,3)
        else 
	        local function showNewPropDialog()
	            G_showNewPropInfo(self.layerNum+1,true,true,nil,v)
	        end
	        local icon,scale=G_getItemIcon(v,iconSize,false,self.layerNum,showNewPropDialog)
	        icon:setAnchorPoint(ccp(0.5,0.5))
	        icon:setPosition(pos)
	        icon:setTouchPriority(-(self.layerNum-1)*20-4)
	        self.bgLayer:addChild(icon)

	        local numLb=GetTTFLabel("x"..FormatNumber(v.num),23)
	        numLb:setAnchorPoint(ccp(1,0))
	        numLb:setScale(1/scale)
	        numLb:setPosition(ccp(icon:getContentSize().width-5,2))
	        icon:addChild(numLb,4)
	        local numBg=LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function ()end)
	        numBg:setAnchorPoint(ccp(1,0))
	        numBg:setContentSize(CCSizeMake(numLb:getContentSize().width*numLb:getScale()+5,numLb:getContentSize().height*numLb:getScale()-5))
	        numBg:setPosition(ccp(icon:getContentSize().width-5,5))
	        numBg:setOpacity(150)
	        icon:addChild(numBg,3)
    	end

        _xIndex=_xIndex+1
        if k%3==0 then
            _xIndex=1
            _posY=_posY-iconSize-20
        end
    end

    sceneGame:addChild(self.dialogLayer,self.layerNum)
end


return boxPreview