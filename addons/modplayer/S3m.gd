"""
	S3M reader by Yui Kinomoto @arlez80
	＊まだかなり中途半端＊
"""

const ModGD: = preload("Mod.gd")

"""
	ファイルから読み込み
	@param	path	File path
	@return	smf
"""
func read_file( path:String ) -> ModGD.Mod:
	var f:File = File.new( )

	if not f.file_exists( path ):
		print( "file %s is not found" % path )
		breakpoint

	f.open( path, f.READ )
	var stream:StreamPeerBuffer = StreamPeerBuffer.new( )
	stream.set_data_array( f.get_buffer( f.get_len( ) ) )
	stream.big_endian = true
	f.close( )

	return self._read( stream )

"""
	配列から読み込み
	@param	data	PoolByteArray
	@return	smf
"""
func read_data( data:PoolByteArray ) -> ModGD.Mod:
	var stream:StreamPeerBuffer = StreamPeerBuffer.new( )
	stream.set_data_array( data )
	stream.big_endian = true
	return self._read( stream )

"""
	読み込み
	@param	stream
	@return	smf
"""
func _read( stream:StreamPeerBuffer ) -> ModGD.Mod:
	var mod:ModGD.Mod = ModGD.Mod.new( )
	mod.name = self._read_string( stream, 28 )
	if stream.get_u8( ) != 0x1A:
		return null
	if stream.get_u8( ) != 0x10:
		return null
	stream.get_u16( )	# skip

	var orders_count:int = stream.get_u16( )
	var inst_count:int = stream.get_u16( )
	var patr_count:int = stream.get_u16( )
	var flags:int = stream.get_u16( )
	var created_with_tracker:int = stream.get_u16( )
	var file_format_version:int = stream.get_u16( )
	mod.magic = self._read_string( stream, 4 )
	if mod.magic != "SCRM":
		return null
	var global_volume:int = stream.get_u8( )
	mod.init_tick = stream.get_u8( )
	var initial_tempo:int = stream.get_u8( )
	var master_volume:int = stream.get_u8( )

	stream.get_32( )	# skip
	stream.get_32( )	# skip
	stream.get_u16( )	# skip
	stream.get_u16( )	# pointer to special data

	var channel_settings:Array = stream.get_partial_data( 32 )[1]
	mod.channel_count = 32

	mod.song_length = orders_count
	mod.song_positions = stream.get_partial_data( orders_count )[1]
	mod.samples = self._read_sample_informations( stream, inst_count )
	mod.patterns = self._read_patterns( stream, patr_count, mod.channel_count )

	return mod

"""
	波形データ読み込む
"""
func _read_sample_data( stream:StreamPeerBuffer, samples:Array ):
	for sample in samples:
		sample.data = stream.get_partial_data( sample.length )[1]

"""
	文字列の読み込み
	@param	stream	Stream
	@param	size	string size
	@return string
"""
func _read_string( stream:StreamPeerBuffer, size:int ) -> String:
	return stream.get_partial_data( size )[1].get_string_from_ascii( )
