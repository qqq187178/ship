xxlExportMag={}

function xxlExportMag:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.dataTb={}
    return nc
end

function xxlExportMag:ins()
    if self.instance == nil then
        self.instance = self:new()
    end
    return self.instance
end

function xxlExportMag:addShipRes(tid)
    local str
    local str2
    if G_isPressedPkg()==true then
      str = "boatImage/pressedPkg/newBoat/boat"..tid.."Image.plist"
      str2 = "boatImage/pressedPkg/newBoat/boat"..tid.."Image.png"
    else
      str = "boatImage/boat/boat"..tid.."Image.plist"
      str2 = "boatImage/boat/boat"..tid.."Image.pvr.ccz"
      if tid==3 or (tid>=11 and tid<=15) then
          str = "boatImage/newBoat/boat"..tid.."Image.plist"
          str2 = "boatImage/newBoat/boat"..tid.."Image.pvr.ccz"
      end 
    end
    xxlExportMag:ins():addPlist({str2})
end

function xxlExportMag:removePlist()
	for m,n in pairs(self.dataTb) do
		local pathStr = self:getPath(m)
		CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile(pathStr..".plist")
		CCTextureCache:sharedTextureCache():removeTextureForKey(m)
	end
	self.dataTb={}
end

--取出文件路径，以便增加.plist后缀
function xxlExportMag:getPath(fileName)
	local startNum = 0
	if string.find(fileName,".pvr.ccz")~=nil then
		startNum = string.find(fileName,".pvr.ccz")
	elseif string.find(fileName,".png")~=nil then
		startNum = string.find(fileName,".png")
	end
	local pathStr = string.sub(fileName, 1, startNum-1)
	return pathStr
end

function xxlExportMag:addPlist(pathTb, isH)
	for k,v in pairs(pathTb) do
		if string.find(v, "accessoryImage2")~=nil or string.find(v, "newTopImages")~=nil
			 or string.find(v, "worldCupLiHua")~=nil then
			error(v.."\n不能在这里导入")
			do return end
		end
		if string.find(v, "%.")==nil then
			error("activityAndNoteDialog2:".."\n导入忘记写图片后缀了吧")
			do return end
		end
	end
	for k,v in pairs(pathTb) do
		self.dataTb[v]=1
		local pathStr = self:getPath(v)
		if isH==false then
		    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile(pathStr..".plist")
		else
			CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
		    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
		    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile(pathStr..".plist")
		    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
		    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
		end
    end
end


