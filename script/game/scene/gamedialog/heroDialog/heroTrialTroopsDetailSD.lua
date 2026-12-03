-- 将领试炼部队详情
heroTrialTroopsDetailSD=newSmallDialog:new()

function heroTrialTroopsDetailSD:new(tankTb)
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    nc.tankTb = tankTb
	return nc
end

function heroTrialTroopsDetailSD:disposeOther()

end

function heroTrialTroopsDetailSD:initContent()
    local tankTb = self.tankTb
    local itemTb={{},{},{},{},{},{}}
    if tankTb then
        for k,v in pairs(tankTb) do
            if v and SizeOfTable(v)>0 then
                local type="o"
                local name,pic,desc,id,noUseIdx,eType,equipId=getItem(v[1],type)
                local num=tonumber(v[2])
                itemTb[k]={name=name,num=num,pic=pic,desc=desc,id=id,type=type,key=v[1],eType=eType,equipId=equipId}
            end
        end
    end

    for k,v in pairs(itemTb) do
        local posX
        local posY
        posX=390-(math.ceil(k/3)-1)*250
        posY=self.dialogHeight-(((k-1)%3)*160+120) - 30

        local bgSp=CCSprite:createWithSpriteFrameName("BgEmptyTank.png")
        bgSp:setScale(100/bgSp:getContentSize().width)
        bgSp:setPosition(ccp(posX,posY))
        self.bgLayer:addChild(bgSp)
        
        if v and SizeOfTable(v)>0 then
            local icon,iconScale=G_getItemIcon(v,100,false)
            local name=v.name or ""
            local num=tonumber(v.num) or 0
            if icon then
                icon:setPosition(ccp(posX,posY))
                self.bgLayer:addChild(icon)

                local str=(name)
                if idx~=1 then
                    str=str.."("..tostring(num)..")"
                end
                local nameLb=GetTTFLabelWrap(str,22,CCSizeMake(240,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                nameLb:setAnchorPoint(ccp(0.5,0.5))
                nameLb:setPosition(ccp(posX,posY-75))
                self.bgLayer:addChild(nameLb)
            end
        end
    end

    --确定
    local function sureHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        self:close()
    end
    local sureItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",sureHandler,1,getlocal("ok"),25)
    local sureMenu=CCMenu:createWithItem(sureItem)
    sureMenu:setPosition(ccp(self.dialogWidth/2,50))
    sureMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    self.bgLayer:addChild(sureMenu)
end
